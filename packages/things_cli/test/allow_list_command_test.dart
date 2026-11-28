import "dart:convert";

import "package:test/test.dart";

import "support/fake_firestore.dart";
import "support/fakes.dart";
import "support/library_fixture.dart";

Map<String, Object?> jsonOut(CliRun run) => jsonDecode(run.out) as Map<String, Object?>;

Map<String, Object?> jsonError(CliRun run) => (jsonDecode(run.err) as Map<String, Object?>)["error"]! as Map<String, Object?>;

void main() {
  late FakeFirestore firestore;

  setUp(() {
    firestore = FakeFirestore();
    seedLibrary(firestore);
  });

  Future<CliRun> run(List<String> args, {bool emailVerified = true}) => runThings(
    args,
    server: firestore.server,
    fileSystem: loggedInFileSystem(emailVerified: emailVerified),
    clock: FakeClock(libraryNow),
  );

  test("add stores the normalized email with the person's own email as ownerEmail, like the app's Settings editor", () async {
    final CliRun result = await run(<String>["allow-list", "add", " Ann@Example.COM ", "--json"]);

    expect(result.exitCode, 0, reason: result.err);
    final FakeWrite write = firestore.commits.single.single;
    expect(write.kind, "set");
    expect(write.path, "users/$fakeUid/inviters/ann@example.com");
    expect(write.fields, <String, Object?>{"email": "ann@example.com", "ownerEmail": "me@example.com"});
    expect(jsonOut(result)["email"], "ann@example.com");
  });

  test("add fails with invalid_email for a text that is not an email, and writes nothing", () async {
    expect(jsonError(await run(<String>["allow-list", "add", "not an email", "--json"]))["code"], "invalid_email");
    expect(firestore.commits, isEmpty);
  });

  test("add fails with email_not_verified when the person's email is not verified", () async {
    expect(jsonError(await run(<String>["allow-list", "add", "ann@example.com", "--json"], emailVerified: false))["code"], "email_not_verified");
    expect(firestore.commits, isEmpty);
  });

  test("list prints the emails of the person's allow-list", () async {
    firestore.documents["users/$fakeUid/inviters/ann@example.com"] = <String, Object?>{"email": "ann@example.com", "ownerEmail": "me@example.com"};
    firestore.documents["users/other/inviters/bob@example.com"] = <String, Object?>{"email": "bob@example.com", "ownerEmail": "o@example.com"};
    final CliRun result = await run(<String>["allow-list", "list", "--json"]);
    expect(jsonOut(result)["emails"], <Object?>["ann@example.com"]);
  });

  test("remove deletes the entry, like the app, and does not fail when it is already gone", () async {
    firestore.documents["users/$fakeUid/inviters/ann@example.com"] = <String, Object?>{"email": "ann@example.com", "ownerEmail": "me@example.com"};
    final CliRun result = await run(<String>["allow-list", "remove", "ANN@example.com", "--json"]);

    expect(result.exitCode, 0, reason: result.err);
    final FakeWrite write = firestore.commits.single.single;
    expect(write.kind, "delete");
    expect(write.path, "users/$fakeUid/inviters/ann@example.com");
    expect(write.mustExist, isFalse);
    expect(firestore.documents.containsKey("users/$fakeUid/inviters/ann@example.com"), isFalse);
    expect((await run(<String>["allow-list", "remove", "ann@example.com", "--json"])).exitCode, 0);
  });
}
