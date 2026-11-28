import "dart:io";

import "package:test/test.dart";
import "package:things_core/things_core.dart";

/// `things/firestore.rules` refuses a write that adds or changes a key outside its list of known keys.
/// A new stored field must be added there too, or every write of it fails in production.
void main() {
  final String rules = File("../../things/firestore.rules").readAsStringSync();

  // The list of known keys: the `keys.hasOnly([...])` of the function, not its type checks below.
  String knownKeys(String name) {
    final int start = rules.indexOf("function $name()");
    expect(start, isNot(-1), reason: "firestore.rules must define $name()");
    final int listStart = rules.indexOf("keys.hasOnly([", start);
    final int listEnd = rules.indexOf("])", listStart);
    expect(listStart, isNot(-1), reason: "$name() must check its keys with keys.hasOnly([...])");
    // Comment lines inside the list do not list keys.
    return rules.substring(listStart, listEnd).split("\n").where((String line) => !line.trim().startsWith("//")).join("\n");
  }

  void expectKnownKeys(String function, Map<String, dynamic> stored) {
    final String body = knownKeys(function);
    for (final String key in stored.keys) {
      expect(body.contains('"$key"'), isTrue, reason: "add the stored key \"$key\" to $function() in things/firestore.rules");
    }
  }

  // The app and the CLI never store `id`, and never store `groupId` on a Thing; the rules list them anyway for old clients.
  test("every stored key of a Thing is known to isValidThing()", () {
    expectKnownKeys("isValidThing", ThingFS(groupId: "g1").toMap());
  });

  test("every stored key of a group is known to isValidGroup()", () {
    expectKnownKeys("isValidGroup", GroupFS().toMap());
  });

  test("every stored key of a user is known to isValidUser()", () {
    expectKnownKeys("isValidUser", UserFS().toMap());
  });
}
