import "dart:convert";
import "dart:io";

import "package:http/http.dart" as http;
import "package:things_cli/src/config/credentials.dart";
import "package:things_cli/src/firestore/firestore_values.dart";

import "fakes.dart";

const String fakeProjectId = "demo-project";
const String fakeDocumentsName = "projects/$fakeProjectId/databases/(default)/documents";
const String fakeUid = "uid-1";

/// A small in-memory Firestore that answers the REST calls of the CLI.
///
/// It keeps every document as plain stored values, so a test can set up the exact stored form of the app
/// and read back what a command wrote. It records every request in [requests].
class FakeFirestore {
  /// Document path (for example `groups/g1/things/t1`) to its stored fields.
  final Map<String, Map<String, Object?>> documents = <String, Map<String, Object?>>{};
  final List<http.Request> requests = <http.Request>[];
  int _autoId = 0;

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

  http.Response _patch(String path, http.Request request) {
    final Map<String, Object?> fields = fromFirestoreFields(
      ((jsonDecode(request.body) as Map<String, Object?>)["fields"] as Map<String, Object?>?) ?? <String, Object?>{},
    );
    final List<String> mask = request.url.queryParametersAll["updateMask.fieldPaths"] ?? <String>[];
    final Map<String, Object?> data = documents.putIfAbsent(path, () => <String, Object?>{});
    for (final String field in mask) {
      if (fields.containsKey(field)) {
        data[field] = fields[field];
      } else {
        data.remove(field);
      }
    }
    return _json(_restDocument(path, data));
  }

  http.Response _create(String collection, http.Request request) {
    final String id = request.url.queryParameters["documentId"] ?? "auto-${++_autoId}";
    final String path = "$collection/$id";
    documents[path] = fromFirestoreFields(((jsonDecode(request.body) as Map<String, Object?>)["fields"]! as Map<String, Object?>));
    return _json(_restDocument(path, documents[path]!));
  }

  Map<String, Object?> _restDocument(String path, Map<String, Object?> data) => <String, Object?>{
    "name": "$fakeDocumentsName/$path",
    "fields": toFirestoreFields(data),
    "createTime": "2026-01-01T00:00:00Z",
    "updateTime": "2026-01-01T00:00:00Z",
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
