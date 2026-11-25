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
  FakeWrite({required this.path, required this.mask, required this.fields, required this.mustExist, this.kind = "update", this.updateTime});

  /// The updateTime precondition of the write, or null.
  final String? updateTime;

  /// "update", "create" (a document that must not exist) or "delete".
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
    final String collectionId = ((query["from"]! as List<Object?>).single! as Map<String, Object?>)["collectionId"]! as String;
    final Map<String, Object?> filter = (query["where"]! as Map<String, Object?>)["fieldFilter"]! as Map<String, Object?>;
    final String field = (filter["field"]! as Map<String, Object?>)["fieldPath"]! as String;
    final Object? value = fromFirestoreValue(filter["value"]! as Map<String, Object?>);
    if (filter["op"] != "ARRAY_CONTAINS") throw StateError("Unsupported query: $query");
    final List<String> paths = documents.keys.where((String p) {
      final List<String> segments = p.split("/");
      return segments.length == 2 && segments.first == collectionId && ((documents[p]![field] as List<Object?>?) ?? <Object?>[]).contains(value);
    }).toList()..sort();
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
        case "create":
          documents[write.path] = Map<String, Object?>.of(write.fields);
        case "delete":
          documents.remove(write.path);
        default:
          _apply(documents.putIfAbsent(write.path, () => <String, Object?>{}), write.mask!, write.fields);
      }
    }
    commits.add(writes);
    return _json(<String, Object?>{
      "writeResults": <Object?>[for (final FakeWrite _ in writes) <String, Object?>{}],
      "commitTime": "2026-01-01T12:00:00Z",
    });
  }

  FakeWrite _parseWrite(Map<String, Object?> raw) {
    final Object? exists = (raw["currentDocument"] as Map<String, Object?>?)?["exists"];
    final String? updateTime = (raw["currentDocument"] as Map<String, Object?>?)?["updateTime"] as String?;
    if (raw["delete"] != null) {
      return FakeWrite(
        path: (raw["delete"]! as String).substring("$fakeDocumentsName/".length),
        mask: null,
        fields: <String, Object?>{},
        mustExist: exists == true || updateTime != null,
        kind: "delete",
        updateTime: updateTime,
      );
    }
    final Map<String, Object?> update = raw["update"]! as Map<String, Object?>;
    final Map<String, Object?>? updateMask = raw["updateMask"] as Map<String, Object?>?;
    return FakeWrite(
      path: (update["name"]! as String).substring("$fakeDocumentsName/".length),
      mask: updateMask == null ? null : (updateMask["fieldPaths"]! as List<Object?>).cast<String>(),
      fields: fromFirestoreFields((update["fields"] as Map<String, Object?>?) ?? <String, Object?>{}),
      mustExist: exists == true || updateTime != null,
      kind: exists == false ? "create" : "update",
      updateTime: updateTime,
    );
  }

  static void _apply(Map<String, Object?> data, List<String> mask, Map<String, Object?> fields) {
    for (final String field in mask) {
      if (fields.containsKey(field)) {
        data[field] = fields[field];
      } else {
        data.remove(field);
      }
    }
  }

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
MemoryFileSystem loggedInFileSystem({String? instanceUrl = "https://things.example.com"}) {
  final MemoryFileSystem fileSystem = MemoryFileSystem();
  fileSystem.files[testCredentialsPath] = jsonEncode(
    Credentials(
      instanceUrl: instanceUrl,
      projectId: fakeProjectId,
      apiKey: "web-api-key",
      uid: fakeUid,
      email: "me@example.com",
      refreshToken: "refresh-secret",
      idToken: "id-secret",
      idTokenExpiresAt: DateTime.utc(2026, 1, 1, 13),
    ).toJson(),
  );
  return fileSystem;
}
