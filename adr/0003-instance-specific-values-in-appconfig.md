# Instance-specific values centralized in AppConfig

## Context

Before this change, values that differ per fork or deployment, but are not secret, were hardcoded at their point of use: the Google Sign-In OAuth client id in `things/lib/main.dart`, the terms-and-conditions and credits URLs in `things/lib/module/auth/login_page.dart` and `things/lib/module/settings/settings_page.dart`, and the list of admin user UIDs in `UserFS.hasAdminAccess()` (`things/lib/module/user/data/user_fs.dart`). Forking the app and pointing it at a new Firebase project meant grepping across unrelated UI and model files to find every value that needed to change, with no single place listing them and no way to turn a feature off (e.g., no terms-and-conditions link) if a fork's owner didn't want it.

None of these values are secrets: Flutter web compiles `const` values directly into the JS bundle served to the browser, so a value is equally visible to anyone inspecting the built app no matter which file declares it. The concern this change addresses is forkability and discoverability, not security; Firestore-side access control is a separate, already-recorded decision (`adr/0002-firestore-security-rules-authorization.md`).

The codebase already had a precedent for a single static holder class for cross-cutting constants: `things/lib/global/build_info.dart`'s `BuildInfo` (private constructor, `static const` fields for build metadata sourced from `--dart-define`).

## Decision

`things/lib/global/app_config.dart`'s `AppConfig` class is the single place for instance-specific, non-secret configuration: `googleOAuthClientId`, `termsAndConditionsUrl`, `creditsUrl` (all `String?`), and `adminUserIds` (`List<String>`). It follows `BuildInfo`'s shape (private unnamed constructor, `static const` fields) so it is never instantiated.

Each nullable field disables the feature it gates when set to `null`, and every consumer checks the value rather than assuming it is set:

- `main.dart` adds `GoogleProvider` to Firebase UI Auth only when `googleOAuthClientId != null`.
- `login_page.dart` only renders the terms `RichText` and only opens the URL when `termsAndConditionsUrl != null`.
- `settings_page.dart` only opens a URL from the credits tap when `creditsUrl != null`.
- `adminUserIds` has no null "off" state (it is not nullable); an empty list means no non-debug admins. In debug builds, `UserFS.hasAdminAccess()` grants access regardless of this list.

Every field's doc comment states what setting it to `null` (or, for `adminUserIds`, an empty list) does, and where to find the right value. A file-level `// ignore_for_file: unnecessary_nullable_for_final_variable_declarations` comment is needed because this deployment's own fields are always non-null; the nullability exists for forks, not for this instance.

**Rejected alternative:** pass these values via `--dart-define` compile-time flags, the way `BuildInfo` does. Rejected because these are per-fork constants that rarely change once set, unlike build metadata that changes every build; keeping them in a Dart file next to their doc comments and Firebase-console pointers is discoverable by reading the code, whereas dart-define flags would need separate documentation and would have to be threaded through the CI workflow and every local run/build command too.

## Consequences

**Positive:**

- One file lists everything a fork should consider changing; each field says what happens if left as-is or set to `null`, so forking no longer requires hunting for hardcoded values across UI and model files.
- Consumers degrade gracefully (hide or no-op the feature) instead of shipping another deployment's placeholder value when a fork leaves a field at its default or sets it to `null`.

**Trade-offs and follow-up:**

- Fields are `const`, so changing them requires a rebuild; they are not runtime-configurable, which is fine since they are non-secret, compiled-in values, not environment secrets.
- Add future instance-specific, non-secret values here rather than inlining them at their call site. Anything that is an actual secret (e.g., an API key needing server-side protection) must not go in this file, since every `const` here ships to the client.
