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

    test("returns null for a text that is not a complete email", () {
      for (final String? text in <String?>[null, "", "ana", "ana@", "@example.com", "ana@example", "a/b@example.com", "ana @example.com"]) {
        expect(UserDirectory.normalizedEmail(text), isNull, reason: "for '$text'");
      }
    });
  });

  group("UserDirectory.inviterFields", () {
    test("holds only the normalized email, which is also the document ID", () {
      expect(UserDirectory.inviterFields(email: "  Ana@Example.COM "), <String, dynamic>{"email": "ana@example.com"});
    });

    test("returns null for a text that is not a complete email", () {
      expect(UserDirectory.inviterFields(email: "ana"), isNull);
    });
  });
}
