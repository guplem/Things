import "dart:convert";

import "package:test/test.dart";
import "package:things_cli/src/auth/token_claims.dart";

String fakeJwt(Map<String, Object?> payload) =>
    "${base64Url.encode(utf8.encode("{}")).replaceAll("=", "")}.${base64Url.encode(utf8.encode(jsonEncode(payload))).replaceAll("=", "")}.sig";

void main() {
  test("reads the email and email_verified claims of an ID token", () {
    final TokenClaims claims = TokenClaims.parse(fakeJwt(<String, Object?>{"email": "Me@Example.com", "email_verified": true}));
    expect(claims.email, "Me@Example.com");
    expect(claims.emailVerified, isTrue);
  });

  test("treats a token that it cannot read as unverified, without an error", () {
    final TokenClaims claims = TokenClaims.parse("not-a-token");
    expect(claims.email, isNull);
    expect(claims.emailVerified, isFalse);
  });
}
