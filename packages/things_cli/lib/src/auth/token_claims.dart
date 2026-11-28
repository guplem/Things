import "dart:convert";

/// The claims of an ID token that the CLI checks before a write that `firestore.rules` would refuse.
///
/// The CLI reads its own token without checking the signature: Firestore checks it. A token that the CLI cannot
/// read counts as unverified, so the CLI asks the person to verify the email instead of sending a refused write.
class TokenClaims {
  const TokenClaims({required this.email, required this.emailVerified});

  factory TokenClaims.parse(String idToken) {
    try {
      final List<String> parts = idToken.split(".");
      final Object? payload = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))));
      if (payload is! Map<String, Object?>) return const TokenClaims(email: null, emailVerified: false);
      return TokenClaims(email: payload["email"] as String?, emailVerified: payload["email_verified"] == true);
    } on Object {
      return const TokenClaims(email: null, emailVerified: false);
    }
  }

  final String? email;
  final bool emailVerified;
}
