import "dart:convert";

import "package:http/http.dart" as http;
import "package:test/test.dart";
import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/firestore/firestore_client.dart";

import "support/fakes.dart";

const String documentsUrl = "https://firestore.googleapis.com/v1/projects/demo-project/databases/(default)/documents";
const String documentsName = "projects/demo-project/databases/(default)/documents";

http.Response jsonResponse(Object body, [int status = 200]) => http.Response(jsonEncode(body), status);

Map<String, Object?> restDocument(String path, Map<String, Object?> fields) => <String, Object?>{
  "name": "$documentsName/$path",
  "fields": fields,
  "createTime": "2026-01-01T00:00:00.000000Z",
  "updateTime": "2026-01-02T00:00:00.000000Z",
};

void main() {
  FirestoreClient clientFor(RecordingHttp server) =>
      FirestoreClient(httpClient: server.client, projectId: "demo-project", idToken: () async => "id-token-1");

  test("getDocument sends the ID token as a Bearer token and decodes the fields", () async {
    final RecordingHttp server = RecordingHttp(
      (http.Request request) async => jsonResponse(
        restDocument("groups/g1", <String, Object?>{
          "name": <String, Object?>{"stringValue": "Home"},
        }),
      ),
    );

    final RemoteDocument? document = await clientFor(server).getDocument("groups/g1");

    final http.Request request = server.requests.single;
    expect(request.method, "GET");
    expect(request.url.toString(), "$documentsUrl/groups/g1");
    expect(request.headers["authorization"], "Bearer id-token-1");
    expect(document!.path, "groups/g1");
    expect(document.id, "g1");
    expect(document.data, <String, Object?>{"name": "Home"});
    expect(document.updateTime, DateTime.utc(2026, 1, 2));
  });

  test("getDocument returns null for a missing document", () async {
    final RecordingHttp server = RecordingHttp(
      (http.Request request) async => jsonResponse(<String, Object?>{
        "error": <String, Object?>{"code": 404, "status": "NOT_FOUND"},
      }, 404),
    );
    expect(await clientFor(server).getDocument("users/nobody"), isNull);
  });

  test("getDocument encodes each path segment", () async {
    final RecordingHttp server = RecordingHttp((http.Request request) async => jsonResponse(restDocument("users/a b", <String, Object?>{})));
    await clientFor(server).getDocument("users/a b");
    expect(server.requests.single.url.toString(), "$documentsUrl/users/a%20b");
  });

  test("listDocuments follows nextPageToken until the last page", () async {
    final RecordingHttp server = RecordingHttp((http.Request request) async {
      if (request.url.queryParameters["pageToken"] == null) {
        return jsonResponse(<String, Object?>{
          "documents": <Object?>[restDocument("groups/g1/things/t1", <String, Object?>{})],
          "nextPageToken": "page-2",
        });
      }
      return jsonResponse(<String, Object?>{
        "documents": <Object?>[restDocument("groups/g1/things/t2", <String, Object?>{})],
      });
    });

    final List<RemoteDocument> documents = await clientFor(server).listDocuments("groups/g1/things", pageSize: 1);

    expect(documents.map((RemoteDocument d) => d.id), <String>["t1", "t2"]);
    expect(server.requests[0].url.toString(), "$documentsUrl/groups/g1/things?pageSize=1");
    expect(server.requests[1].url.toString(), "$documentsUrl/groups/g1/things?pageSize=1&pageToken=page-2");
  });

  test("listDocuments returns an empty list for an empty collection", () async {
    final RecordingHttp server = RecordingHttp((http.Request request) async => jsonResponse(<String, Object?>{}));
    expect(await clientFor(server).listDocuments("groups/g1/things"), isEmpty);
  });

  test("runQuery posts the structured query and skips results that hold no document", () async {
    final RecordingHttp server = RecordingHttp(
      (http.Request request) async => jsonResponse(<Object?>[
        <String, Object?>{"document": restDocument("groups/g1", <String, Object?>{}), "readTime": "2026-01-01T00:00:00Z"},
        <String, Object?>{"readTime": "2026-01-01T00:00:00Z"},
      ]),
    );

    final List<RemoteDocument> documents = await clientFor(
      server,
    ).runQuery(FirestoreClient.arrayContainsQuery(collectionId: "groups", field: "members", value: "uid-1"));

    final http.Request request = server.requests.single;
    expect(request.method, "POST");
    expect(request.url.toString(), "$documentsUrl:runQuery");
    expect(jsonDecode(request.body), <String, Object?>{
      "structuredQuery": <String, Object?>{
        "from": <Object?>[
          <String, Object?>{"collectionId": "groups"},
        ],
        "where": <String, Object?>{
          "fieldFilter": <String, Object?>{
            "field": <String, Object?>{"fieldPath": "members"},
            "op": "ARRAY_CONTAINS",
            "value": <String, Object?>{"stringValue": "uid-1"},
          },
        },
      },
    });
    expect(documents.single.id, "g1");
  });

  test("runQuery under a parent document posts to that document", () async {
    final RecordingHttp server = RecordingHttp((http.Request request) async => jsonResponse(<Object?>[]));
    await clientFor(server).runQuery(<String, Object?>{}, parentPath: "groups/g1");
    expect(server.requests.single.url.toString(), "$documentsUrl/groups/g1:runQuery");
  });

  test("createDocument posts typed fields with the chosen document id", () async {
    final RecordingHttp server = RecordingHttp(
      (http.Request request) async => jsonResponse(
        restDocument("groups/g1/things/t9", <String, Object?>{
          "name": <String, Object?>{"stringValue": "Read"},
        }),
      ),
    );

    final RemoteDocument created = await clientFor(server).createDocument("groups/g1/things", <String, Object?>{"name": "Read"}, documentId: "t9");

    final http.Request request = server.requests.single;
    expect(request.method, "POST");
    expect(request.url.toString(), "$documentsUrl/groups/g1/things?documentId=t9");
    expect(jsonDecode(request.body), <String, Object?>{
      "fields": <String, Object?>{
        "name": <String, Object?>{"stringValue": "Read"},
      },
    });
    expect(created.id, "t9");
  });

  test("patchDocument sends one updateMask.fieldPaths parameter per field", () async {
    final RecordingHttp server = RecordingHttp(
      (http.Request request) async => jsonResponse(restDocument("groups/g1/things/t1", <String, Object?>{})),
    );

    await clientFor(
      server,
    ).patchDocument("groups/g1/things/t1", <String, Object?>{"lastRejection": null}, updateMask: <String>["lastRejection", "name"]);

    final http.Request request = server.requests.single;
    expect(request.method, "PATCH");
    expect(request.url.queryParametersAll["updateMask.fieldPaths"], <String>["lastRejection", "name"]);
    expect(jsonDecode(request.body), <String, Object?>{
      "fields": <String, Object?>{
        "lastRejection": <String, Object?>{"nullValue": null},
      },
    });
  });

  test("commit sends every update in one request, each with its update mask and the precondition that the document exists", () async {
    final RecordingHttp server = RecordingHttp(
      (http.Request request) async => jsonResponse(<String, Object?>{"writeResults": <Object?>[], "commitTime": "2026-01-01T00:00:00Z"}),
    );

    await clientFor(server).commit(<DocumentWrite>[
      const DocumentUpdate(path: "users/u1", data: <String, Object?>{"activeThing": null}, updateMask: <String>["activeThing"]),
      const DocumentUpdate(path: "groups/g1/things/t1", data: <String, Object?>{"lastRejection": "x"}, updateMask: <String>["lastRejection"]),
    ]);

    final http.Request request = server.requests.single;
    expect(request.method, "POST");
    expect(request.url.toString(), "$documentsUrl:commit");
    expect(jsonDecode(request.body), <String, Object?>{
      "writes": <Object?>[
        <String, Object?>{
          "update": <String, Object?>{
            "name": "$documentsName/users/u1",
            "fields": <String, Object?>{
              "activeThing": <String, Object?>{"nullValue": null},
            },
          },
          "updateMask": <String, Object?>{
            "fieldPaths": <Object?>["activeThing"],
          },
          "currentDocument": <String, Object?>{"exists": true},
        },
        <String, Object?>{
          "update": <String, Object?>{
            "name": "$documentsName/groups/g1/things/t1",
            "fields": <String, Object?>{
              "lastRejection": <String, Object?>{"stringValue": "x"},
            },
          },
          "updateMask": <String, Object?>{
            "fieldPaths": <Object?>["lastRejection"],
          },
          "currentDocument": <String, Object?>{"exists": true},
        },
      ],
    });
  });

  test("commit also creates a document that must not exist yet, and deletes one that must exist", () async {
    final RecordingHttp server = RecordingHttp((http.Request request) async => jsonResponse(<String, Object?>{"writeResults": <Object?>[]}));

    await clientFor(server).commit(<DocumentWrite>[
      const DocumentCreate(path: "groups/g2/things/new", data: <String, Object?>{"name": "A"}),
      const DocumentDelete(path: "groups/g1/things/old"),
    ]);

    expect(jsonDecode(server.requests.single.body), <String, Object?>{
      "writes": <Object?>[
        <String, Object?>{
          "update": <String, Object?>{
            "name": "$documentsName/groups/g2/things/new",
            "fields": <String, Object?>{
              "name": <String, Object?>{"stringValue": "A"},
            },
          },
          "currentDocument": <String, Object?>{"exists": false},
        },
        <String, Object?>{
          "delete": "$documentsName/groups/g1/things/old",
          "currentDocument": <String, Object?>{"exists": true},
        },
      ],
    });
  });

  test("commit sends the updateTime precondition instead of exists when a write has one", () async {
    final RecordingHttp server = RecordingHttp((http.Request request) async => jsonResponse(<String, Object?>{"writeResults": <Object?>[]}));
    await clientFor(server).commit(<DocumentWrite>[
      const DocumentUpdate(path: "groups/g1", data: <String, Object?>{}, updateMask: <String>["needs"], updateTime: "2026-01-01T00:00:00.123456Z"),
      const DocumentDelete(path: "groups/g1/things/t1", updateTime: "2026-01-01T00:00:00.654321Z"),
    ]);
    final List<Object?> writes = (jsonDecode(server.requests.single.body) as Map<String, Object?>)["writes"]! as List<Object?>;
    expect((writes[0]! as Map<String, Object?>)["currentDocument"], <String, Object?>{"updateTime": "2026-01-01T00:00:00.123456Z"});
    expect((writes[1]! as Map<String, Object?>)["currentDocument"], <String, Object?>{"updateTime": "2026-01-01T00:00:00.654321Z"});
  });

  test("getDocument keeps the exact updateTime text, for a later precondition", () async {
    final RecordingHttp server = RecordingHttp(
      (http.Request request) async => jsonResponse(<String, Object?>{
        "name": "$documentsName/groups/g1",
        "fields": <String, Object?>{},
        "updateTime": "2026-01-02T03:04:05.123456789Z",
      }),
    );
    expect((await clientFor(server).getDocument("groups/g1"))!.updateTimeText, "2026-01-02T03:04:05.123456789Z");
  });

  final Map<String, (int, String, String)> preconditionFailures = <String, (int, String, String)>{
    "a changed document": (400, "FAILED_PRECONDITION", ErrorCode.concurrentChange),
    "a document that already exists": (409, "ALREADY_EXISTS", ErrorCode.alreadyExists),
  };
  for (final MapEntry<String, (int, String, String)> entry in preconditionFailures.entries) {
    test("commit maps ${entry.key} to ${entry.value.$3}", () async {
      final RecordingHttp server = RecordingHttp(
        (http.Request request) async => jsonResponse(<String, Object?>{
          "error": <String, Object?>{"code": entry.value.$1, "status": entry.value.$2},
        }, entry.value.$1),
      );
      await expectLater(
        clientFor(server).commit(<DocumentWrite>[const DocumentDelete(path: "groups/g1/things/t1")]),
        throwsA(isA<CliException>().having((CliException e) => e.code, "code", entry.value.$3)),
      );
    });
  }

  test("commit sends array transforms, a set without precondition, and a delete that may find nothing", () async {
    final RecordingHttp server = RecordingHttp((http.Request request) async => jsonResponse(<String, Object?>{"writeResults": <Object?>[]}));
    await clientFor(server).commit(<DocumentWrite>[
      const DocumentArrayUnion(path: "groups/g1", field: "members", values: <Object?>["u2"]),
      const DocumentArrayRemove(path: "groups/g1", field: "members", values: <Object?>["u3"]),
      const DocumentSet(path: "users/u1/inviters/a@b.co", data: <String, Object?>{"email": "a@b.co"}),
      const DocumentDelete(path: "users/u1/inviters/a@b.co", mustExist: false),
    ]);
    final List<Object?> writes = (jsonDecode(server.requests.single.body) as Map<String, Object?>)["writes"]! as List<Object?>;
    expect(writes[0], <String, Object?>{
      "update": <String, Object?>{"name": "$documentsName/groups/g1", "fields": <String, Object?>{}},
      "updateMask": <String, Object?>{"fieldPaths": <Object?>[]},
      "updateTransforms": <Object?>[
        <String, Object?>{
          "fieldPath": "members",
          "appendMissingElements": <String, Object?>{
            "values": <Object?>[
              <String, Object?>{"stringValue": "u2"},
            ],
          },
        },
      ],
      "currentDocument": <String, Object?>{"exists": true},
    });
    expect(
      (((writes[1]! as Map<String, Object?>)["updateTransforms"]! as List<Object?>).single! as Map<String, Object?>).keys,
      contains("removeAllFromArray"),
    );
    expect(writes[2], <String, Object?>{
      "update": <String, Object?>{
        "name": "$documentsName/users/u1/inviters/a@b.co",
        "fields": <String, Object?>{
          "email": <String, Object?>{"stringValue": "a@b.co"},
        },
      },
    });
    expect(writes[3], <String, Object?>{"delete": "$documentsName/users/u1/inviters/a@b.co"});
  });

  test("equalsQuery builds a collection group query when asked", () {
    expect(FirestoreClient.equalsQuery(collectionId: "inviters", field: "email", value: "a@b.co", allDescendants: true), <String, Object?>{
      "from": <Object?>[
        <String, Object?>{"collectionId": "inviters", "allDescendants": true},
      ],
      "where": <String, Object?>{
        "fieldFilter": <String, Object?>{
          "field": <String, Object?>{"fieldPath": "email"},
          "op": "EQUAL",
          "value": <String, Object?>{"stringValue": "a@b.co"},
        },
      },
    });
  });

  test("commit maps a missing document to not_found", () async {
    final RecordingHttp server = RecordingHttp(
      (http.Request request) async => jsonResponse(<String, Object?>{
        "error": <String, Object?>{"code": 404, "status": "NOT_FOUND"},
      }, 404),
    );
    await expectLater(
      clientFor(server).commit(<DocumentUpdate>[
        const DocumentUpdate(path: "users/u1", data: <String, Object?>{}, updateMask: <String>["a"]),
      ]),
      throwsA(isA<CliException>().having((CliException e) => e.code, "code", ErrorCode.notFound)),
    );
  });

  test("deleteDocument sends DELETE", () async {
    final RecordingHttp server = RecordingHttp((http.Request request) async => jsonResponse(<String, Object?>{}));
    await clientFor(server).deleteDocument("groups/g1/things/t1");
    expect(server.requests.single.method, "DELETE");
    expect(server.requests.single.url.toString(), "$documentsUrl/groups/g1/things/t1");
  });

  final Map<int, String> statusCodes = <int, String>{
    401: ErrorCode.sessionExpired,
    403: ErrorCode.permissionDenied,
    404: ErrorCode.notFound,
    500: ErrorCode.firestoreError,
  };
  for (final MapEntry<int, String> entry in statusCodes.entries) {
    test("maps HTTP ${entry.key} to ${entry.value}, without the token in the message", () async {
      final RecordingHttp server = RecordingHttp(
        (http.Request request) async => jsonResponse(<String, Object?>{
          "error": <String, Object?>{"code": entry.key, "status": "SOME_STATUS", "message": "details"},
        }, entry.key),
      );
      await expectLater(
        clientFor(server).deleteDocument("groups/g1"),
        throwsA(
          isA<CliException>()
              .having((CliException e) => e.code, "code", entry.value)
              .having((CliException e) => e.message, "message", isNot(contains("id-token-1"))),
        ),
      );
    });
  }

  test("maps a connection failure to network", () async {
    final RecordingHttp server = RecordingHttp((http.Request request) async => throw http.ClientException("Failed host lookup", request.url));
    await expectLater(
      clientFor(server).getDocument("groups/g1"),
      throwsA(isA<CliException>().having((CliException e) => e.code, "code", ErrorCode.network)),
    );
  });
}
