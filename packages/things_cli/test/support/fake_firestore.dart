import "dart:convert";
import "dart:io";

import "package:http/http.dart" as http;
import "package:things_cli/src/config/credentials.dart";
import "package:things_cli/src/firestore/firestore_values.dart";

import "fakes.dart";

const String fakeProjectId = "demo-project";
const String fakeDocumentsName = "projects/$fakeProjectId/databases/(default)/documents";
const String fakeUid = "uid-1";

/// One document write as the fake server received it.
class FakeWrite {
  FakeWrite({
    required this.path,
    required this.mask,
    required this.fields,
    required this.mustExist,
    this.kind = "update",
    this.updateTime,
    this.arrayRemoves = const <String, List<Object?>>{},
  });

  /// For an "update": the array removes that the same write applies after its fields (field to values).
  final Map<String, List<Object?>> arrayRemoves;

  /// The updateTime precondition of the write, or null.
  final String? updateTime;

  /// "update", "create" (a document that must not exist), "set" (no precondition), "delete", "union" or "remove"
  /// (array transforms; [mask] then holds the one field and [fields] holds it with the values).
  final String kind;

  /// The document path for an update, or the collection path for a create.
  final String path;

  /// The update mask, or null for a create.
  final List<String>? mask;
  final Map<String, Object?> fields;

  /// Whether the write had the precondition that the document exists.
  final bool mustExist;
}

/// A small in-memory Firestore that answers the REST calls of the CLI.
///
/// It keeps every document as plain stored values, so a test can set up the exact stored form of the app
/// and read back what a command wrote. It records every request in [requests].
class FakeFirestore {
  /// Document path (for example `groups/g1/things/t1`) to its stored fields.
  final Map<String, Map<String, Object?>> documents = <String, Map<String, Object?>>{};
  final List<http.Request> requests = <http.Request>[];

  /// Each `documents:commit` request, as its list of writes, in the order received. A failed commit is not listed.
  final List<List<FakeWrite>> commits = <List<FakeWrite>>[];

  /// Each create (POST to a collection).
  final List<FakeWrite> creates = <FakeWrite>[];

  /// Runs just before a commit is applied, to change the data between a command's load and its write.
  /// Call [touch] in it to mark a document as changed by someone else.
  void Function()? beforeCommit;

  final Map<String, String> _updateTimes = <String, String>{};
  int _clock = 0;

  /// The update time of a document, as Firestore reports it. It changes on every write.
  String updateTimeOf(String path) => _updateTimes.putIfAbsent(path, _nextUpdateTime);

  /// Marks the document at [path] as changed by another client: its update time changes.
  void touch(String path) => _updateTimes[path] = _nextUpdateTime();

  String _nextUpdateTime() => "2026-01-01T00:00:00.${(++_clock).toString().padLeft(6, "0")}123Z";
  int _autoId = 0;

  /// Every structured query received, in order.
  final List<Map<String, Object?>> queries = <Map<String, Object?>>[];

  /// Every applied write, commits first in order, then creates.
  List<FakeWrite> get appliedWrites => <FakeWrite>[...commits.expand((List<FakeWrite> c) => c), ...creates];

  /// The requests that change data (PATCH, POST to a collection, DELETE).
  List<http.Request> get writes => requests.where((http.Request r) => r.method != "GET" && !r.url.path.endsWith(":runQuery")).toList();

  RecordingHttp get server => RecordingHttp((http.Request request) async {
    requests.add(request);
    return _handle(request);
  });

  http.Response _handle(http.Request request) {
    const String prefix = "/v1/$fakeDocumentsName";
    final String fullPath = Uri.decodeComponent(request.url.path);
    if (request.url.host != "firestore.googleapis.com" || !fullPath.startsWith(prefix)) {
      throw StateError("Unexpected request: ${request.method} ${request.url}");
    }
    String path = fullPath.substring(prefix.length);
    if (path.startsWith("/")) path = path.substring(1);

    if (request.method == "POST" && path.endsWith(":runQuery")) return _runQuery(request);
    if (request.method == "POST" && path == ":commit") return _commit(request);
    final bool isDocument = path.split("/").length.isEven;
    switch (request.method) {
      case "GET":
        return isDocument ? _get(path) : _list(path, request.url.queryParameters);
      case "PATCH":
        return _patch(path, request);
      case "POST":
        return _create(path, request);
    }
    throw StateError("Unexpected request: ${request.method} ${request.url}");
  }

  http.Response _get(String path) {
    final Map<String, Object?>? data = documents[path];
    if (data == null) {
      return _json(<String, Object?>{
        "error": <String, Object?>{"code": 404, "status": "NOT_FOUND"},
      }, 404);
    }
    return _json(_restDocument(path, data));
  }

  http.Response _list(String collection, Map<String, String> query) {
    final List<String> paths =
        documents.keys.where((String p) => p.startsWith("$collection/") && p.split("/").length == collection.split("/").length + 1).toList()..sort();
    final int pageSize = int.parse(query["pageSize"] ?? "300");
    final int start = int.parse(query["pageToken"] ?? "0");
    final int end = (start + pageSize).clamp(0, paths.length);
    return _json(<String, Object?>{
      if (end > start) "documents": <Object?>[for (final String p in paths.sublist(start, end)) _restDocument(p, documents[p]!)],
      if (end < paths.length) "nextPageToken": "$end",
    });
  }

  http.Response _runQuery(http.Request request) {
    final Map<String, Object?> query = (jsonDecode(request.body) as Map<String, Object?>)["structuredQuery"]! as Map<String, Object?>;
    final Map<String, Object?> from = (query["from"]! as List<Object?>).single! as Map<String, Object?>;
    final String collectionId = from["collectionId"]! as String;
    final bool allDescendants = from["allDescendants"] == true;
    final Map<String, Object?> filter = (query["where"]! as Map<String, Object?>)["fieldFilter"]! as Map<String, Object?>;
    final String field = (filter["field"]! as Map<String, Object?>)["fieldPath"]! as String;
    final Object? value = fromFirestoreValue(filter["value"]! as Map<String, Object?>);
    bool matches(Map<String, Object?> data) => switch (filter["op"]) {
      "ARRAY_CONTAINS" => ((data[field] as List<Object?>?) ?? <Object?>[]).contains(value),
      "EQUAL" => data[field] == value,
      _ => throw StateError("Unsupported query: $query"),
    };
    final List<String> paths = documents.keys.where((String p) {
      final List<String> segments = p.split("/");
      final bool inCollection = allDescendants
          ? segments.length >= 2 && segments[segments.length - 2] == collectionId
          : segments.length == 2 && segments.first == collectionId;
      return inCollection && matches(documents[p]!);
    }).toList()..sort();
    queries.add(query);
    return _json(<Object?>[
      for (final String p in paths) <String, Object?>{"document": _restDocument(p, documents[p]!)},
      <String, Object?>{"readTime": "2026-01-01T00:00:00Z"},
    ]);
  }

  http.Response _commit(http.Request request) {
    final List<FakeWrite> writes = <FakeWrite>[
      for (final Object? raw in (jsonDecode(request.body) as Map<String, Object?>)["writes"]! as List<Object?>)
        _parseWrite(raw! as Map<String, Object?>),
    ];
    beforeCommit?.call();
    // Firestore applies all the writes of a commit, or none of them.
    if (writes.any((FakeWrite w) => w.mustExist && !documents.containsKey(w.path))) {
      return _json(<String, Object?>{
        "error": <String, Object?>{"code": 404, "status": "NOT_FOUND", "message": "No document to update"},
      }, 404);
    }
    if (writes.any((FakeWrite w) => w.updateTime != null && (!documents.containsKey(w.path) || updateTimeOf(w.path) != w.updateTime))) {
      return _json(<String, Object?>{
        "error": <String, Object?>{"code": 400, "status": "FAILED_PRECONDITION"},
      }, 400);
    }
    if (writes.any((FakeWrite w) => w.kind == "create" && documents.containsKey(w.path))) {
      return _json(<String, Object?>{
        "error": <String, Object?>{"code": 409, "status": "ALREADY_EXISTS"},
      }, 409);
    }
    for (final FakeWrite write in writes) {
      touch(write.path);
      switch (write.kind) {
        case "create" || "set":
          documents[write.path] = Map<String, Object?>.of(write.fields);
        case "delete":
          documents.remove(write.path);
        case "union":
          final String field = write.mask!.single;
          final List<Object?> current = List<Object?>.of((documents[write.path]![field] as List<Object?>?) ?? <Object?>[]);
          for (final Object? value in write.fields[field]! as List<Object?>) {
            if (!current.any((Object? c) => jsonEncode(c) == jsonEncode(value))) current.add(value);
          }
          documents[write.path]![field] = current;
        case "remove":
          final String field = write.mask!.single;
          final List<Object?> values = write.fields[field]! as List<Object?>;
          documents[write.path]![field] = ((documents[write.path]![field] as List<Object?>?) ?? <Object?>[])
              .where((Object? c) => !values.any((Object? v) => jsonEncode(c) == jsonEncode(v)))
              .toList();
        default:
          final Map<String, Object?> data = documents.putIfAbsent(write.path, () => <String, Object?>{});
          _apply(data, write.mask!, write.fields);
          for (final MapEntry<String, List<Object?>> remove in write.arrayRemoves.entries) {
            data[remove.key] = ((data[remove.key] as List<Object?>?) ?? <Object?>[])
                .where((Object? c) => !remove.value.any((Object? v) => jsonEncode(c) == jsonEncode(v)))
                .toList();
          }
      }
    }
    commits.add(writes);
    return _json(<String, Object?>{
      "writeResults": <Object?>[for (final FakeWrite _ in writes) <String, Object?>{}],
      "commitTime": "2026-01-01T12:00:00Z",
    });
  }

  FakeWrite _parseWrite(Map<String, Object?> raw) {
    final Map<String, Object?>? currentDocument = raw["currentDocument"] as Map<String, Object?>?;
    final Object? exists = currentDocument?["exists"];
    final String? updateTime = currentDocument?["updateTime"] as String?;
    final bool mustExist = exists == true || updateTime != null;
    if (raw["delete"] != null) {
      return FakeWrite(
        path: (raw["delete"]! as String).substring("$fakeDocumentsName/".length),
        mask: null,
        fields: <String, Object?>{},
        mustExist: mustExist,
        kind: "delete",
        updateTime: updateTime,
      );
    }
    final Map<String, Object?> update = raw["update"]! as Map<String, Object?>;
    final String path = (update["name"]! as String).substring("$fakeDocumentsName/".length);
    final List<Object?>? transforms = raw["updateTransforms"] as List<Object?>?;
    final Map<String, Object?>? updateMask = raw["updateMask"] as Map<String, Object?>?;
    final List<String> maskPaths = updateMask == null ? <String>[] : (updateMask["fieldPaths"]! as List<Object?>).cast<String>();
    if (transforms != null && maskPaths.isNotEmpty) {
      // An update with fields and array removes in the same write.
      return FakeWrite(
        path: path,
        mask: maskPaths,
        fields: fromFirestoreFields((update["fields"] as Map<String, Object?>?) ?? <String, Object?>{}),
        mustExist: mustExist,
        updateTime: updateTime,
        arrayRemoves: <String, List<Object?>>{
          for (final Object? raw in transforms)
            ((raw! as Map<String, Object?>)["fieldPath"]!
                as String): (((raw as Map<String, Object?>)["removeAllFromArray"]! as Map<String, Object?>)["values"]! as List<Object?>)
                .map((Object? v) => fromFirestoreValue(v! as Map<String, Object?>))
                .toList(),
        },
      );
    }
    if (transforms != null) {
      final Map<String, Object?> transform = transforms.single! as Map<String, Object?>;
      final bool union = transform.containsKey("appendMissingElements");
      final List<Object?> values =
          ((transform[union ? "appendMissingElements" : "removeAllFromArray"]! as Map<String, Object?>)["values"]! as List<Object?>)
              .map((Object? v) => fromFirestoreValue(v! as Map<String, Object?>))
              .toList();
      final String field = transform["fieldPath"]! as String;
      return FakeWrite(
        path: path,
        mask: <String>[field],
        fields: <String, Object?>{field: values},
        mustExist: mustExist,
        kind: union ? "union" : "remove",
        updateTime: updateTime,
      );
    }
    return FakeWrite(
      path: path,
      mask: updateMask == null ? null : (updateMask["fieldPaths"]! as List<Object?>).cast<String>(),
      fields: fromFirestoreFields((update["fields"] as Map<String, Object?>?) ?? <String, Object?>{}),
      mustExist: mustExist,
      kind: exists == false ? "create" : (updateMask == null && currentDocument == null ? "set" : "update"),
      updateTime: updateTime,
    );
  }

  // A mask path can name a nested key (`unmetGroupNeeds.`g1``): it sets or deletes only that key.
  static void _apply(Map<String, Object?> data, List<String> mask, Map<String, Object?> fields) {
    for (final String path in mask) {
      final List<String> segments = _segments(path);
      Map<String, Object?>? target = data;
      Map<String, Object?>? source = fields;
      for (final String segment in segments.take(segments.length - 1)) {
        target = (target![segment] ??= <String, Object?>{}) as Map<String, Object?>;
        source = source?[segment] as Map<String, Object?>?;
      }
      if (source != null && source.containsKey(segments.last)) {
        target![segments.last] = source[segments.last];
      } else {
        target!.remove(segments.last);
      }
    }
  }

  static List<String> _segments(String path) => RegExp(
    r"`((?:[^`\\]|\\.)*)`|[^.]+",
  ).allMatches(path).map((Match m) => m.group(1)?.replaceAllMapped(RegExp(r"\\(.)"), (Match e) => e.group(1)!) ?? m.group(0)!).toList();

  http.Response _patch(String path, http.Request request) {
    final Map<String, Object?> fields = fromFirestoreFields(
      ((jsonDecode(request.body) as Map<String, Object?>)["fields"] as Map<String, Object?>?) ?? <String, Object?>{},
    );
    if (request.url.queryParameters["currentDocument.exists"] == "true" && !documents.containsKey(path)) {
      return _json(<String, Object?>{
        "error": <String, Object?>{"code": 404, "status": "NOT_FOUND"},
      }, 404);
    }
    final Map<String, Object?> data = documents.putIfAbsent(path, () => <String, Object?>{});
    _apply(data, request.url.queryParametersAll["updateMask.fieldPaths"] ?? <String>[], fields);
    return _json(_restDocument(path, data));
  }

  http.Response _create(String collection, http.Request request) {
    final String id = request.url.queryParameters["documentId"] ?? "auto-${++_autoId}";
    final String path = "$collection/$id";
    // Like Firestore: a create with a chosen id never overwrites an existing document.
    if (documents.containsKey(path)) {
      return _json(<String, Object?>{
        "error": <String, Object?>{"code": 409, "status": "ALREADY_EXISTS"},
      }, 409);
    }
    documents[path] = fromFirestoreFields(((jsonDecode(request.body) as Map<String, Object?>)["fields"]! as Map<String, Object?>));
    creates.add(FakeWrite(path: collection, mask: null, fields: Map<String, Object?>.of(documents[path]!), mustExist: false));
    return _json(_restDocument(path, documents[path]!));
  }

  Map<String, Object?> _restDocument(String path, Map<String, Object?> data) => <String, Object?>{
    "name": "$fakeDocumentsName/$path",
    "fields": toFirestoreFields(data),
    "createTime": "2026-01-01T00:00:00Z",
    "updateTime": updateTimeOf(path),
  };

  http.Response _json(Object body, [int status = 200]) => http.Response(jsonEncode(body), status);
}

/// The stored documents that `packages/things_core` pins as the app's stored form.
Map<String, Map<String, Object?>> coreFixtures() {
  final Object? decoded = jsonDecode(File("../things_core/test/fixtures/stored_documents.json").readAsStringSync());
  return (decoded! as Map<String, Object?>).map(
    (String key, Object? value) => MapEntry<String, Map<String, Object?>>(key, Map<String, Object?>.of(value! as Map<String, Object?>)),
  );
}

/// Credentials of a logged-in person whose cached ID token is valid at the default test clock.
/// An ID token in the JWT form, with the claims that the CLI reads (the signature is not checked).
String fakeIdToken({String email = "me@example.com", bool emailVerified = true}) {
  String part(Object value) => base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll("=", "");
  return "${part(<String, Object?>{"alg": "none"})}.${part(<String, Object?>{"email": email, "email_verified": emailVerified})}.signature";
}

MemoryFileSystem loggedInFileSystem({String? instanceUrl = "https://things.example.com", bool emailVerified = true}) {
  final MemoryFileSystem fileSystem = MemoryFileSystem();
  fileSystem.files[testCredentialsPath] = jsonEncode(
    Credentials(
      instanceUrl: instanceUrl,
      projectId: fakeProjectId,
      apiKey: "web-api-key",
      uid: fakeUid,
      email: "me@example.com",
      refreshToken: "refresh-secret",
      idToken: fakeIdToken(emailVerified: emailVerified),
      idTokenExpiresAt: DateTime.utc(2026, 1, 1, 13),
    ).toJson(),
  );
  return fileSystem;
}
