import "package:test/test.dart";
import "package:things_cli/src/firestore/firestore_values.dart";

void main() {
  group("toFirestoreValue", () {
    test("encodes each scalar type with its REST tag", () {
      expect(toFirestoreValue(null), <String, Object?>{"nullValue": null});
      expect(toFirestoreValue(true), <String, Object?>{"booleanValue": true});
      expect(toFirestoreValue(42), <String, Object?>{"integerValue": "42"});
      expect(toFirestoreValue(-7), <String, Object?>{"integerValue": "-7"});
      expect(toFirestoreValue(0.5), <String, Object?>{"doubleValue": 0.5});
      expect(toFirestoreValue("hi"), <String, Object?>{"stringValue": "hi"});
    });

    test("encodes non-finite doubles as the strings that the REST API expects", () {
      expect(toFirestoreValue(double.nan), <String, Object?>{"doubleValue": "NaN"});
      expect(toFirestoreValue(double.infinity), <String, Object?>{"doubleValue": "Infinity"});
      expect(toFirestoreValue(double.negativeInfinity), <String, Object?>{"doubleValue": "-Infinity"});
    });

    test("encodes a DateTime as a UTC timestamp with microseconds", () {
      final DateTime local = DateTime.utc(2026, 3, 4, 5, 6, 7, 8, 9).toLocal();
      expect(toFirestoreValue(local), <String, Object?>{"timestampValue": "2026-03-04T05:06:07.008009Z"});
    });

    test("encodes lists, sets and maps recursively", () {
      expect(toFirestoreValue(<Object?>[1, "a"]), <String, Object?>{
        "arrayValue": <String, Object?>{
          "values": <Object?>[
            <String, Object?>{"integerValue": "1"},
            <String, Object?>{"stringValue": "a"},
          ],
        },
      });
      expect(toFirestoreValue(<String>{"x"}), <String, Object?>{
        "arrayValue": <String, Object?>{
          "values": <Object?>[
            <String, Object?>{"stringValue": "x"},
          ],
        },
      });
      expect(toFirestoreValue(<String, Object?>{"k": null}), <String, Object?>{
        "mapValue": <String, Object?>{
          "fields": <String, Object?>{
            "k": <String, Object?>{"nullValue": null},
          },
        },
      });
    });

    test("encodes empty lists and maps without the inner key", () {
      expect(toFirestoreValue(<Object?>[]), <String, Object?>{"arrayValue": <String, Object?>{}});
      expect(toFirestoreValue(<String, Object?>{}), <String, Object?>{"mapValue": <String, Object?>{}});
    });

    test("rejects a type that the app never stores", () {
      expect(() => toFirestoreValue(Object()), throwsArgumentError);
      expect(() => toFirestoreValue(<int, Object?>{1: 1}), throwsArgumentError);
    });
  });

  group("fromFirestoreValue", () {
    test("decodes each scalar type", () {
      expect(fromFirestoreValue(<String, Object?>{"nullValue": null}), isNull);
      expect(fromFirestoreValue(<String, Object?>{"booleanValue": false}), isFalse);
      expect(fromFirestoreValue(<String, Object?>{"integerValue": "42"}), 42);
      expect(fromFirestoreValue(<String, Object?>{"doubleValue": 1.5}), 1.5);
      expect(fromFirestoreValue(<String, Object?>{"stringValue": "hi"}), "hi");
    });

    test("keeps an integer above 2^53 exact, because the REST API sends it as a string", () {
      expect(fromFirestoreValue(<String, Object?>{"integerValue": "9007199254740993"}), 9007199254740993);
    });

    test("decodes a whole-number double as a double, not an int", () {
      final Object? value = fromFirestoreValue(<String, Object?>{"doubleValue": 3});
      expect(value, isA<double>());
      expect(value, 3.0);
    });

    test("decodes the non-finite double strings", () {
      expect(fromFirestoreValue(<String, Object?>{"doubleValue": "NaN"}), isNaN);
      expect(fromFirestoreValue(<String, Object?>{"doubleValue": "Infinity"}), double.infinity);
      expect(fromFirestoreValue(<String, Object?>{"doubleValue": "-Infinity"}), double.negativeInfinity);
    });

    test("decodes a timestamp as a UTC DateTime and drops digits below microseconds", () {
      final Object? value = fromFirestoreValue(<String, Object?>{"timestampValue": "2026-03-04T05:06:07.008009123Z"});
      expect(value, DateTime.utc(2026, 3, 4, 5, 6, 7, 8, 9));
      expect((value! as DateTime).isUtc, isTrue);
    });

    test("decodes empty and nested arrays and maps", () {
      expect(fromFirestoreValue(<String, Object?>{"arrayValue": <String, Object?>{}}), <Object?>[]);
      expect(fromFirestoreValue(<String, Object?>{"mapValue": <String, Object?>{}}), <String, Object?>{});
      expect(
        fromFirestoreValue(<String, Object?>{
          "mapValue": <String, Object?>{
            "fields": <String, Object?>{
              "list": <String, Object?>{
                "arrayValue": <String, Object?>{
                  "values": <Object?>[
                    <String, Object?>{"integerValue": "1"},
                  ],
                },
              },
            },
          },
        }),
        <String, Object?>{
          "list": <Object?>[1],
        },
      );
    });

    test("rejects a value with an unknown or unsupported tag", () {
      expect(() => fromFirestoreValue(<String, Object?>{"geoPointValue": <String, Object?>{}}), throwsFormatException);
      expect(() => fromFirestoreValue(<String, Object?>{}), throwsFormatException);
    });
  });

  test("a document with every value type that the app stores survives a round trip", () {
    final Map<String, Object?> document = <String, Object?>{
      "name": "Water the plants",
      "description": null,
      "importance": 0.75,
      "durationMin": 300000000,
      "completionDates": <Object?>["2026-01-01T10:00:00.000", "2026-01-02T10:00:00.000"],
      "lastRejection": DateTime.utc(2026, 1, 3, 4, 5, 6, 7, 8),
      "needs": <Object?>[],
      "weeklySchedule": <String, Object?>{
        "monday": <Object?>[
          <String, Object?>{"start": "08:00", "end": "09:30"},
        ],
      },
      "useLightMode": false,
      "unmetNeeds": <String, Object?>{},
    };

    final Map<String, Object?> encoded = toFirestoreFields(document);
    expect(fromFirestoreFields(encoded), document);
  });
}
