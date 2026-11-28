import "dart:convert";

import "package:http/http.dart" as http;
import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/firestore/firestore_values.dart";
import "package:things_cli/src/http_errors.dart";

/// A Firestore document with its fields as plain Dart values.
class RemoteDocument {
  const RemoteDocument({required this.path, required this.data, this.createTime, this.updateTime, this.updateTimeText});

  /// The path from the database root, for example `groups/g1/things/t1`.
  final String path;
  final Map<String, Object?> data;
  final DateTime? createTime;
  final DateTime? updateTime;

  /// [updateTime] exactly as Firestore sent it (with nanoseconds), for a `currentDocument.updateTime` precondition.
  final String? updateTimeText;

  String get id => path.split("/").last;
}

/// One write of a [FirestoreClient.commit]. Each kind carries the precondition that keeps it safe.
sealed class DocumentWrite {
  const DocumentWrite({required this.path});

  final String path;
}

/// A partial update of one existing document: [data] holds the fields to write, [updateMask] names them.
/// A field path in [updateMask] that [data] does not contain is deleted (also a nested one, see [fieldPath]).
class DocumentUpdate extends DocumentWrite {
  const DocumentUpdate({
    required super.path,
    required this.data,
    required this.updateMask,
    this.updateTime,
    this.arrayRemoves = const <String, List<Object?>>{},
  });

  final Map<String, Object?> data;
  final List<String> updateMask;

  /// Array fields to remove values from in the same write, like `FieldValue.arrayRemove`: field to values.
  final Map<String, List<Object?>> arrayRemoves;

  /// When set, the document must still have this update time. Use it when [data] rewrites a list or a map from a
  /// loaded copy, so a change by someone else in between fails the commit instead of being lost.
  final String? updateTime;
}

/// The creation of a document that must not exist yet, with all its fields.
class DocumentCreate extends DocumentWrite {
  const DocumentCreate({required super.path, required this.data});

  final Map<String, Object?> data;
}

/// The deletion of a document that must exist.
class DocumentDelete extends DocumentWrite {
  const DocumentDelete({required super.path, this.updateTime, this.mustExist = true});

  /// When set, the document must still have this update time (see [DocumentUpdate.updateTime]).
  final String? updateTime;

  /// False to succeed also when the document is already gone, like the app's `DocumentReference.delete()`.
  final bool mustExist;
}

/// A write of a whole document with no precondition: it creates the document or replaces it, like the app's `set()`.
class DocumentSet extends DocumentWrite {
  const DocumentSet({required super.path, required this.data});

  final Map<String, Object?> data;
}

/// Adds [values] to the array [field] of an existing document, each only once, like `FieldValue.arrayUnion`.
class DocumentArrayUnion extends DocumentWrite {
  const DocumentArrayUnion({required super.path, required this.field, required this.values, this.updateTime});

  final String field;
  final List<Object?> values;

  /// When set, the document must still have this update time (see [DocumentUpdate.updateTime]).
  final String? updateTime;
}

/// Removes every [values] element from the array [field] of an existing document, like `FieldValue.arrayRemove`.
class DocumentArrayRemove extends DocumentWrite {
  const DocumentArrayRemove({required super.path, required this.field, required this.values, this.updateTime});

  final String field;
  final List<Object?> values;

  /// When set, the document must still have this update time (see [DocumentUpdate.updateTime]).
  final String? updateTime;
}

/// The REST field path of the nested field [segments] (for example a key of a map field). A segment that is not a
/// plain identifier (a document id can start with a digit or hold a `-`) goes between backticks.
/// Reference: https://firebase.google.com/docs/firestore/reference/rest/v1/DocumentMask
String fieldPath(List<String> segments) => segments
    .map(
      (String segment) =>
          RegExp(r"^[a-zA-Z_][a-zA-Z_0-9]*$").hasMatch(segment) ? segment : "`${segment.replaceAll(r"\", r"\\").replaceAll("`", r"\`")}`",
    )
    .join(".");

/// Returns a valid ID token of the person.
typedef IdTokenProvider = Future<String> Function();

/// A small client for the Firestore REST API, authenticated as the person.
///
/// It sends the ID token of the person, so `things/firestore.rules` decide what the person may read and write.
/// Reference: https://firebase.google.com/docs/firestore/reference/rest
class FirestoreClient {
  FirestoreClient({required http.Client httpClient, required this.projectId, required IdTokenProvider idToken})
    : _http = httpClient,
      _idToken = idToken;

  final http.Client _http;
  final String projectId;
  final IdTokenProvider _idToken;

  /// A structured query for the documents of [collectionId] whose array [field] contains [value].
  static Map<String, Object?> arrayContainsQuery({required String collectionId, required String field, required Object? value}) => <String, Object?>{
    "from": <Object?>[
      <String, Object?>{"collectionId": collectionId},
    ],
    "where": <String, Object?>{
      "fieldFilter": <String, Object?>{
        "field": <String, Object?>{"fieldPath": field},
        "op": "ARRAY_CONTAINS",
        "value": toFirestoreValue(value),
      },
    },
  };

  /// A structured query for the documents of [collectionId] whose [field] equals [value]. With [allDescendants],
  /// it is a collection group query: it searches every collection named [collectionId] in the database.
  static Map<String, Object?> equalsQuery({
    required String collectionId,
    required String field,
    required Object? value,
    bool allDescendants = false,
  }) => <String, Object?>{
    "from": <Object?>[
      <String, Object?>{"collectionId": collectionId, if (allDescendants) "allDescendants": true},
    ],
    "where": <String, Object?>{
      "fieldFilter": <String, Object?>{
        "field": <String, Object?>{"fieldPath": field},
        "op": "EQUAL",
        "value": toFirestoreValue(value),
      },
    },
  };

  /// Returns the document at [path], or null if it does not exist.
  Future<RemoteDocument?> getDocument(String path) async {
    final http.Response response = await _send("GET", _url(path));
    if (response.statusCode == 404) return null;
    _check(response);
    return _parseDocument(jsonDecode(response.body) as Map<String, Object?>);
  }

  /// Returns every document of the collection at [collectionPath], page by page.
  Future<List<RemoteDocument>> listDocuments(String collectionPath, {int pageSize = 300}) async {
    final List<RemoteDocument> documents = <RemoteDocument>[];
    String? pageToken;
    do {
      final http.Response response = await _send("GET", _url(collectionPath, <String, String>{"pageSize": "$pageSize", "pageToken": ?pageToken}));
      _check(response);
      final Map<String, Object?> body = jsonDecode(response.body) as Map<String, Object?>;
      for (final Object? document in (body["documents"] as List<Object?>?) ?? <Object?>[]) {
        documents.add(_parseDocument(document! as Map<String, Object?>));
      }
      pageToken = body["nextPageToken"] as String?;
    } while (pageToken != null && pageToken.isNotEmpty);
    return documents;
  }

  /// Runs a [structuredQuery] under the document at [parentPath] (the database root when empty).
  ///
  /// Reference: https://firebase.google.com/docs/firestore/reference/rest/v1/StructuredQuery
  Future<List<RemoteDocument>> runQuery(Map<String, Object?> structuredQuery, {String parentPath = ""}) async {
    final Uri url = _url(parentPath, null, ":runQuery");
    final http.Response response = await _send("POST", url, <String, Object?>{"structuredQuery": structuredQuery});
    _check(response);
    // Each result holds a document, except entries that only report progress (readTime, skippedResults).
    return (jsonDecode(response.body) as List<Object?>)
        .map((Object? result) => (result! as Map<String, Object?>)["document"])
        .whereType<Map<String, Object?>>()
        .map(_parseDocument)
        .toList();
  }

  /// Creates a document in [collectionPath]. Firestore picks the id when [documentId] is null.
  Future<RemoteDocument> createDocument(String collectionPath, Map<String, Object?> data, {String? documentId}) async {
    final Uri url = _url(collectionPath, <String, String>{"documentId": ?documentId});
    final http.Response response = await _send("POST", url, <String, Object?>{"fields": toFirestoreFields(data)});
    _check(response);
    return _parseDocument(jsonDecode(response.body) as Map<String, Object?>);
  }

  /// Writes the fields of [updateMask] to the document at [path] and leaves every other field as it is.
  ///
  /// A field in [updateMask] that [data] does not contain is deleted from the document.
  Future<RemoteDocument> patchDocument(String path, Map<String, Object?> data, {required List<String> updateMask}) async {
    final Uri url = _url(path, <String, Object>{"updateMask.fieldPaths": updateMask});
    final http.Response response = await _send("PATCH", url, <String, Object?>{"fields": toFirestoreFields(data)});
    _check(response);
    return _parseDocument(jsonDecode(response.body) as Map<String, Object?>);
  }

  /// Applies [writes] in one atomic commit: Firestore applies all of them or none.
  ///
  /// An update and a delete require their document to exist, like the app's `DocumentReference.update()`, so a
  /// commit never creates a document by accident. A create requires that its document does not exist yet.
  /// A failed precondition fails the whole commit (a missing document with the code `not_found`).
  /// Reference: https://firebase.google.com/docs/firestore/reference/rest/v1/projects.databases.documents/commit
  Future<void> commit(List<DocumentWrite> writes) async {
    _check(await _send("POST", _url("", null, ":commit"), commitBody(writes)));
  }

  /// The request body that [commit] sends for [writes]. Public so a test can replay the exact body against the rules.
  Map<String, Object?> commitBody(List<DocumentWrite> writes) {
    Map<String, Object?> encode(DocumentWrite write) => switch (write) {
      DocumentUpdate() => <String, Object?>{
        "update": <String, Object?>{"name": "$_documentsName/${write.path}", "fields": toFirestoreFields(write.data)},
        "updateMask": <String, Object?>{"fieldPaths": write.updateMask},
        if (write.arrayRemoves.isNotEmpty)
          "updateTransforms": <Object?>[
            for (final MapEntry<String, List<Object?>> remove in write.arrayRemoves.entries)
              <String, Object?>{
                "fieldPath": remove.key,
                "removeAllFromArray": <String, Object?>{"values": remove.value.map(toFirestoreValue).toList()},
              },
          ],
        "currentDocument": _existing(write.updateTime),
      },
      DocumentCreate() => <String, Object?>{
        "update": <String, Object?>{"name": "$_documentsName/${write.path}", "fields": toFirestoreFields(write.data)},
        "currentDocument": <String, Object?>{"exists": false},
      },
      DocumentDelete() => <String, Object?>{
        "delete": "$_documentsName/${write.path}",
        if (write.mustExist || write.updateTime != null) "currentDocument": _existing(write.updateTime),
      },
      DocumentSet() => <String, Object?>{
        "update": <String, Object?>{"name": "$_documentsName/${write.path}", "fields": toFirestoreFields(write.data)},
      },
      DocumentArrayUnion() => _transform(write.path, write.field, "appendMissingElements", write.values, write.updateTime),
      DocumentArrayRemove() => _transform(write.path, write.field, "removeAllFromArray", write.values, write.updateTime),
    };
    return <String, Object?>{"writes": writes.map(encode).toList()};
  }

  // A transform with an empty update mask changes only that field, on a document that must exist.
  Map<String, Object?> _transform(String path, String field, String kind, List<Object?> values, String? updateTime) => <String, Object?>{
    "update": <String, Object?>{"name": "$_documentsName/$path", "fields": <String, Object?>{}},
    "updateMask": <String, Object?>{"fieldPaths": <Object?>[]},
    "updateTransforms": <Object?>[
      <String, Object?>{
        "fieldPath": field,
        kind: <String, Object?>{"values": values.map(toFirestoreValue).toList()},
      },
    ],
    "currentDocument": _existing(updateTime),
  };

  // An update time also requires the document to exist, so it replaces the exists precondition.
  static Map<String, Object?> _existing(String? updateTime) =>
      updateTime == null ? <String, Object?>{"exists": true} : <String, Object?>{"updateTime": updateTime};

  Future<void> deleteDocument(String path) async {
    _check(await _send("DELETE", _url(path)));
  }

  String get _documentsName => "projects/$projectId/databases/(default)/documents";

  Uri _url(String path, [Map<String, Object>? query, String suffix = ""]) {
    final List<String> segments = <String>[..."v1/$_documentsName".split("/"), ...path.split("/").where((String s) => s.isNotEmpty)];
    segments.last = "${segments.last}$suffix";
    return Uri(scheme: "https", host: "firestore.googleapis.com", pathSegments: segments, queryParameters: query);
  }

  Future<http.Response> _send(String method, Uri url, [Map<String, Object?>? body]) async {
    final String token = await _idToken();
    final http.Request request = http.Request(method, url)..headers["authorization"] = "Bearer $token";
    if (body != null) {
      request.headers["content-type"] = "application/json";
      request.body = jsonEncode(body);
    }
    return sendOrNetworkError("Firestore", () async => http.Response.fromStream(await _http.send(request)));
  }

  void _check(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    final Object? status = googleApiError(response)["status"];
    final String detail = "HTTP ${response.statusCode}${status is String ? " $status" : ""}";
    switch (response.statusCode) {
      case 401:
        throw CliException(ErrorCode.sessionExpired, "Firestore did not accept the login ($detail). Run `things login` again.");
      case 403:
        throw CliException(ErrorCode.permissionDenied, "You do not have access to this data ($detail).");
      case 404:
        throw CliException(ErrorCode.notFound, "The document does not exist ($detail).");
      case 409:
        throw CliException(ErrorCode.alreadyExists, "The document already exists ($detail).");
    }
    if (status == "FAILED_PRECONDITION") {
      throw CliException(ErrorCode.concurrentChange, "The data changed while the command ran ($detail). Nothing was written.");
    }
    throw CliException(ErrorCode.firestoreError, "Firestore refused the request ($detail).");
  }

  RemoteDocument _parseDocument(Map<String, Object?> json) {
    final String name = json["name"]! as String;
    final String prefix = "$_documentsName/";
    return RemoteDocument(
      path: name.startsWith(prefix) ? name.substring(prefix.length) : name,
      data: fromFirestoreFields((json["fields"] as Map<String, Object?>?) ?? <String, Object?>{}),
      createTime: json["createTime"] == null ? null : DateTime.parse(json["createTime"]! as String),
      updateTime: json["updateTime"] == null ? null : DateTime.parse(json["updateTime"]! as String),
      updateTimeText: json["updateTime"] as String?,
    );
  }
}
