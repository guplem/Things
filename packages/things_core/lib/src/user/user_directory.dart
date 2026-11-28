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

  static const String _emailPattern = r"^[!-.0-?A-~]+@[!-.0-?A-~]+\.[!-.0-?A-~]+$";

  // The stored keys come from UserFS, so a profile is a projection of the user document.
  static const List<String> _publicKeys = <String>["displayName", "photoURL", "colorSelected"];

  /// The fields of `publicProfiles/{uid}` for [user]. `firestore.rules` accepts these keys only.
  static Map<String, dynamic> publicProfileFields(UserFS user) {
    final Map<String, dynamic> all = user.toMap();
    final Map<String, dynamic> fields = <String, dynamic>{for (final String key in _publicKeys) key: all[key]};
    // Other members' apps load the photo, and firestore.rules accepts only https.
    final Object? photo = fields["photoURL"];
    if (photo is! String || !photo.startsWith("https://")) fields["photoURL"] = null;
    return fields;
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

  /// [email], trimmed and lowercased, or null when it is not a complete plain-ASCII email.
  ///
  /// `firestore.rules` compares allow-list entries with the lowercased email of the sign-in token, so every
  /// email that the app writes or queries goes through this function. Only printable ASCII is accepted:
  /// for those characters Dart's `toLowerCase()` and the rules' `lower()` agree by construction.
  static String? normalizedEmail(String? email) {
    final String trimmed = (email ?? "").trim();
    // Check before lowercasing: toLowerCase() can turn a non-ASCII letter (for example "İ") into ASCII-looking text.
    if (!RegExp(r"^[!-~]+$").hasMatch(trimmed)) return null;
    final String normalized = trimmed.toLowerCase();
    // The same pattern as isNormalizedEmail in firestore.rules: printable ASCII without "@" and "/" (a "/" cannot
    // be in a document ID), one "@", and a dot in the domain. test/fixtures/email_cases.json pins both sides.
    if (!RegExp(_emailPattern).hasMatch(normalized)) return null;
    return normalized;
  }

  /// The fields of the allow-list entry `users/{uid}/inviters/{email}`, or null when either email is not valid.
  ///
  /// The document ID is the normalized [email]. [ownerEmail] is the email of the owner's sign-in token:
  /// the member picker shows it, so a display name alone cannot impersonate someone.
  static Map<String, dynamic>? inviterFields({required String email, required String? ownerEmail}) {
    final String? normalized = normalizedEmail(email);
    final String? normalizedOwner = normalizedEmail(ownerEmail);
    if (normalized == null || normalizedOwner == null) return null;
    return <String, dynamic>{"email": normalized, "ownerEmail": normalizedOwner};
  }
}
