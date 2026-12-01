# A pure-Dart CLI is a second client of the Firestore schema

## Context

People and AI assistants need to use their Things from a terminal. The program is `packages/things_cli/`. It must read and write the same Firestore data as the web app. It must work on any fork, and it must not give anyone more access than the app gives.

## Decision

The CLI is a second client of the Firestore schema. It acts as the person, never as an administrator.

- **Pure Dart.** `packages/things_cli/` imports nothing from `things/` and depends on `things_core` and a few small packages (`args`, `http`, `timezone`). It does not need Flutter.
- **Same authorization as the app.** The CLI signs in with the Firebase Auth REST API (email and password, then a refresh-token exchange). It calls the Firestore REST API with the ID token of the person as the Bearer token. So `things/firestore.rules` stay the only authorization layer (ADR 0002). The CLI uses no admin SDK and no service account.
- **Fork-portable.** No Firebase project is built in (ADR 0003, ADR 0004). `things login --instance <URL>` reads the project id and the web API key from `<URL>/__/firebase/init.json`. The options `--project-id` and `--api-key` replace it.
- **Credentials.** The CLI never stores the password. It writes `credentials.json` in a configuration folder. The folder comes from `--config-dir`, then `THINGS_CONFIG_DIR`, then the platform default. The file holds the instance, project id, public API key, uid, email, refresh token, and a cached ID token with its expiry. The CLI reuses the ID token until one minute before it expires. The CLI writes the file atomically and owner-only (mode 600 in a folder with mode 700 on POSIX). On Windows, it relies on the ACL of `%APPDATA%`. `things logout` or a password change revokes the access.
- **Output contract.** With `--json`, stdout holds exactly one JSON document. Errors go to stderr with a stable `code` (`ErrorCode` in `lib/src/cli_exception.dart`). Never rename a code; add a new one. An error can add fields beside `code` and `message` (`CliException.details`, for example `configDir` on `not_logged_in`); never rename one either. The `snapshot` file has a `version` field. Raise it only when a field is removed or changes meaning, and document the format in the package README. The exit code is 64 for a usage error and 1 for every other error.
- **Testable.** `CliContext` holds every outside dependency (HTTP client, clock, file system, environment, terminal). Tests use fakes and never call the network (ADR 0007).
- **Schema coupling.** The CLI reads stored field names by hand (for example `members` and `name` of a group). When a `@MappableField(key:)` changes (ADR 0010), update the CLI in the same change. The models and the decision logic live in the pure-Dart package `packages/things_core/` (ADR 0012). The Thing and group commands depend on it: they decode each document with the core mappers and take every decision (state, next Thing) from the core, so they cannot drift from the app. Only the transport commands (`login`, `groups`) still read field names by hand.
- **Time zone: never the machine's.** The CLI often runs on a server in UTC, so it never reads the zone of the machine. `RunZone` (`lib/src/time/run_zone.dart`) takes the zone of each run from the `--tz` option only. No environment variable and no stored default exist, so each call states its zone. A zone is an IANA name (any case) or a fixed offset. The IANA database comes from the `timezone` package and is compiled into the program. `needsTimeZone` is true by default: such a command fails with `time_zone_required` before it reads or writes anything when `--tz` is absent. Only a command that never loads the person's Things overrides it with false, with a comment; a test pins that list. `loadLibrary` always needs the zone, so no Thing reaches the core with plain UTC dates, which the core would read in the zone of the machine. An unknown `--tz` fails with `time_zone_unknown` on every command. A date option without an offset is a wall-clock time in the run's zone. A time that does not exist or that happens twice fails with `local_time_invalid`; the CLI never guesses. The CLI converts every stored date to a `TZDateTime` in the run's zone (`thingInZone`, `userInZone`) and passes "now" the same way, so the core reads the days and hours of that zone (ADR 0012). Like the app on the web, the CLI records moments to the millisecond and matches `--at` to the millisecond, so a printed time goes back into a command.
- **Same calls as the app.** A Thing or group command passes the core the same inputs that the app passes, and writes the same fields with the same partial update. For example, `next` and the app's `updateActiveThing` both call `Prioritization.pickActiveThing` with the user document, so both respect the unmet Needs (issue #73). When the app changes how it calls the core, change the CLI in the same pull request. The group commands send the app's write shapes: partial updates, `arrayUnion`/`arrayRemove` on `members` and `needs`, and the app's allow-list documents. `things/firestore_rules_test/write_shapes.test.js` replays each shape against the rules, and also replays the exact REST bodies that the commands send (`packages/things_cli/test/fixtures/rest_bodies.json`) through the emulator's REST endpoint.
- **Checks before a refused write are only help.** The CLI reads `email_verified` from its own ID token and checks the 5-person limit before it writes, so the person gets a clear error code. The rules still decide.
- **Confirmation for destructive changes.** A command that deletes a group, leaves it, or removes a member or a Need fails with `confirmation_required` (exit code 64) unless it gets `--yes`. Such a command also accepts only a group id or an exact name. The agent skill tells an assistant to ask the person before it passes `--yes`.
- **CI.** `packages/check.sh` loops over `packages/*`. For each package, it runs the codegen (only when the package uses build_runner), the format check, `dart analyze --fatal-infos`, and `dart test`, twice: in the zone of the machine (UTC on the CI runner), then with `TZ=Europe/Madrid`, so a date that depends on the zone of the machine fails. It runs inside the existing required `analyze-and-test` job, so the merge ruleset needs no change. The app and each package include the lint rules of `analysis_options.shared.yaml`.

**Rejected alternatives:**

- Admin SDK with a service account: rejected because it bypasses the security rules and needs one secret per fork.
- Import of the `things/` models: rejected because it pulls Flutter into the CLI.
- Google sign-in in the CLI: rejected for now because it needs an OAuth client per fork and a browser flow.
- Refresh token only, with no cached ID token: rejected because every command would need one extra network call.
- The zone of the machine, or a guessed default zone: rejected because a server in UTC would silently read "today" and "9:00" in the wrong zone.
- A `THINGS_TZ` environment variable or a stored default zone: rejected by the owner. The person travels, so a stale default would silently read the wrong zone; the assistant passes the current zone on each call.
- A separate CI job: rejected because the required-check ruleset would need a change.

The release binaries, the install scripts, and their non-required checks are in `0014-cli-release-pipeline.md`.

## Consequences

**Positive:** the CLI cannot do more than the person can do in the app. It works on every fork with no build-time setting. Tests are fast and need no emulator.

**Trade-offs and follow-up:** the time zone database adds about 0.5 MB to the program, and every call that needs a zone must pass `--tz`. The CLI supports only accounts that have a password. The group query still names the `members` field by hand. A leaked `credentials.json` gives access until the person logs out or changes the password.
