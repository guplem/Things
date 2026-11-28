import "dart:convert";
import "dart:io";

import "package:test/test.dart";
import "package:things_core/things_core.dart";

void main() {
  group("UserDirectory.publicProfileFields", () {
    test("keeps only the public fields of the user, with their stored keys", () {
      final UserFS user = UserFS(
        id: "u1",
        displayName: "Ana",
        email: "ana@example.com",
        photoURL: "https://example.com/ana.png",
        colorSelected: 42,
        activeThing: "t1",
        activeThingGroup: "g1",
        avoidedGroups: <String>{"g2"},
        sessionDuration: const Duration(hours: 1),
      );
      expect(UserDirectory.publicProfileFields(user), <String, dynamic>{
        "displayName": "Ana",
        "photoURL": "https://example.com/ana.png",
        "colorSelected": 42,
      });
    });

    test("writes null for a photo that is not an https URL, because other members' apps load it", () {
      for (final String photo in <String>[
        "http://example.com/a.png",
        "data:image/png;base64,AAAA",
        "javascript:alert(1)",
        "HTTPS://example.com/a.png",
      ]) {
        expect(
          UserDirectory.publicProfileFields(UserFS(id: "u1", photoURL: photo))["photoURL"],
          isNull,
          reason: "for '$photo'",
        );
      }
    });

    test("writes null for a missing name or photo", () {
      expect(UserDirectory.publicProfileFields(UserFS(id: "u1", colorSelected: 1)), <String, dynamic>{
        "displayName": null,
        "photoURL": null,
        "colorSelected": 1,
      });
    });
  });

  group("UserDirectory.userFromPublicProfile", () {
    test("builds a user that holds only the public fields", () {
      final UserFS user = UserDirectory.userFromPublicProfile(
        uid: "u1",
        profile: <String, dynamic>{"displayName": "Ana", "photoURL": "https://example.com/ana.png", "colorSelected": 42},
      );
      expect(user.id, "u1");
      expect(user.displayName, "Ana");
      expect(user.photoURL, "https://example.com/ana.png");
      expect(user.colorSelected, 42);
      expect(user.email, isNull);
      expect(user.activeThing, isNull);
    });

    test("ignores keys that are not public", () {
      final UserFS user = UserDirectory.userFromPublicProfile(
        uid: "u1",
        profile: <String, dynamic>{"displayName": "Ana", "email": "ana@example.com"},
      );
      expect(user.displayName, "Ana");
      expect(user.email, isNull);
    });

    test("returns a placeholder with only the uid when a value has the wrong type", () {
      final UserFS user = UserDirectory.userFromPublicProfile(uid: "u1", profile: <String, dynamic>{"displayName": "Ana", "colorSelected": "red"});
      expect(user.id, "u1");
      expect(user.displayName, isNull);
      expect(user.colorSelected, UserFS().colorSelected);
    });

    test("returns a placeholder with only the uid when the profile does not exist yet", () {
      final UserFS user = UserDirectory.userFromPublicProfile(uid: "u1", profile: null);
      expect(user.id, "u1");
      expect(user.displayName, isNull);
      expect(user.photoURL, isNull);
      expect(user.colorSelected, UserFS().colorSelected);
    });
  });

  group("UserDirectory.normalizedEmail", () {
    test("trims and lowercases the email", () {
      expect(UserDirectory.normalizedEmail("  Ana@Example.COM "), "ana@example.com");
    });

    test("returns null for a text that is not a complete plain-ASCII email", () {
      // Non-ASCII is refused: the rules' lower() and Dart's toLowerCase() could disagree on it.
      for (final String? text in <String?>[
        null,
        "",
        "ana",
        "ana@",
        "@example.com",
        "ana@example",
        "a/b@example.com",
        "ana @example.com",
        "çana@example.com",
        "ana@exämple.com",
        "İ@example.com",
      ]) {
        expect(UserDirectory.normalizedEmail(text), isNull, reason: "for '$text'");
      }
    });
  });

  group("UserDirectory.normalizedEmail and firestore.rules accept the same emails", () {
    // The rules test reads the same file, so the Dart check and isNormalizedEmail cannot drift apart.
    final Map<String, dynamic> cases = jsonDecode(File("test/fixtures/email_cases.json").readAsStringSync()) as Map<String, dynamic>;

    test("accepts every valid case as it is", () {
      for (final String email in (cases["valid"] as List<dynamic>).cast<String>()) {
        expect(UserDirectory.normalizedEmail(email), email, reason: "for '$email'");
      }
    });

    test("refuses every invalid case that lowercasing cannot fix", () {
      for (final String email in (cases["invalid"] as List<dynamic>).cast<String>()) {
        // An uppercase email is valid input for the app, which lowercases it; the rules see only the lowercased form.
        if (email != email.toLowerCase()) continue;
        expect(UserDirectory.normalizedEmail(email), isNull, reason: "for '$email'");
      }
    });
  });

  group("UserDirectory.inviterFields", () {
    test("holds the normalized allowed email (also the document ID) and the normalized email of the owner", () {
      expect(UserDirectory.inviterFields(email: "  Ana@Example.COM ", ownerEmail: "Bo@Example.com"), <String, dynamic>{
        "email": "ana@example.com",
        "ownerEmail": "bo@example.com",
      });
    });

    test("returns null when either email is not a complete plain-ASCII email", () {
      expect(UserDirectory.inviterFields(email: "ana", ownerEmail: "bo@example.com"), isNull);
      expect(UserDirectory.inviterFields(email: "ana@example.com", ownerEmail: null), isNull);
      expect(UserDirectory.inviterFields(email: "ana@example.com", ownerEmail: "bö@example.com"), isNull);
    });
  });
}
