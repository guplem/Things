import "package:things_core/src/user/user_fs.dart";

/// The documents that let other people see a user without access to the private `users` document.
///
/// `users/{uid}` is readable only by its owner (see `firestore.rules`). Two other parts are visible to others:
/// - `publicProfiles/{uid}` holds what a group member list shows: name, photo and color. Any signed-in
///   user can read one by ID; nobody can list them.
/// - `users/{uid}/inviters/{email}` is the allow-list: the people who may add the user to their groups.
///   A person whose verified email is in the list can find the user in the member picker.
abstract final class UserDirectory {
  static const String publicProfilesCollection = "publicProfiles";
  static const String invitersCollection = "inviters";

  // The stored keys come from UserFS, so a profile is a projection of the user document.
  static const List<String> _publicKeys = <String>["displayName", "photoURL", "colorSelected"];

  /// The fields of `publicProfiles/{uid}` for [user]. `firestore.rules` accepts these keys only.
  static Map<String, dynamic> publicProfileFields(UserFS user) {
    final Map<String, dynamic> all = user.toMap();
    return <String, dynamic>{for (final String key in _publicKeys) key: all[key]};
  }

  /// A user that holds only the public fields of [profile], or only [uid] when the profile does not exist yet or cannot be read.
  static UserFS userFromPublicProfile({required String uid, required Map<String, dynamic>? profile}) {
    if (profile == null) return UserFS(id: uid);
    try {
      return UserFSMapper.fromMap(<String, dynamic>{
        for (final String key in _publicKeys)
          if (profile[key] != null) key: profile[key],
        "id": uid,
      });
    } catch (_) {
      // Another person writes this document. One bad value must not break the member list of a whole group.
      return UserFS(id: uid);
    }
  }

  /// [email], trimmed and lowercased, or null when it is not a complete email.
  ///
  /// `firestore.rules` compares allow-list entries with the lowercased email of the sign-in token, so every
  /// email that the app writes or queries goes through this function.
  static String? normalizedEmail(String? email) {
    final String normalized = (email ?? "").trim().toLowerCase();
    if (!RegExp(r"^[^\s@/]+@[^\s@/]+\.[^\s@/]+$").hasMatch(normalized)) return null;
    return normalized;
  }

  /// The fields of the allow-list entry `users/{uid}/inviters/{email}`, or null when [email] is not a complete email.
  /// The document ID is the same normalized email.
  static Map<String, dynamic>? inviterFields({required String email}) {
    final String? normalized = normalizedEmail(email);
    if (normalized == null) return null;
    return <String, dynamic>{"email": normalized};
  }
}
