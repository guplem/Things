# Instance-specific values read by AppConfig from build-time defines

## Context

Some values differ per fork or deployment ("instance") but are not secret: the Google Sign-In OAuth client id, the terms-and-conditions link, the credits name and link, and the admin user ids. A fork that copies the repository must not ship another instance's values. It must not show the author's name, link to the author's pages, or grant admin access to the author's user id.

None of these values is a secret. Flutter web compiles them into the JavaScript bundle, so any visitor can read them. The concern is forkability, not security. Firestore access control is a separate decision (`adr/0002-firestore-security-rules-authorization.md`).

## Decision

The repository holds no instance's value, with one exception that the owner chose: the credits. `things/lib/global/app_config.dart` (`AppConfig`) reads six values with `String.fromEnvironment`: `FIREBASE_PROJECT_ID`, `GOOGLE_OAUTH_CLIENT_ID`, `TERMS_AND_CONDITIONS_URL`, `CREDITS_NAME`, `CREDITS_URL`, and `ADMIN_USER_IDS` (comma-separated). An empty value means "off", except for the credits: `CREDITS_NAME` and `CREDITS_URL` fall back to the author of the project (`originalAuthorName`, `originalAuthorUrl` in `AppConfig`), because the credits name who made the project, not who runs an instance. A fork keeps them unless it sets its own values or changes the code. The fields are `static final`, not `const`, because they run a trim and parse step.

Each consumer checks its value and hides the feature when it is null:

- `main.dart` adds `GoogleProvider` only when `googleOAuthClientId` is not null.
- The login page shows the terms link only when `termsAndConditionsUrl` is not null.
- Settings always shows the credits line. The text comes from the parametrized localized string `credits(name)`, and the line opens `creditsUrl`.
- `adminUserIds` is a list. An empty list means no admins in release builds. Debug builds give admin access to everyone.

Where the values come from:

- **Deploy:** the workflow passes GitHub repository variables of the same names to `flutter build web` with `--dart-define`. The author's values live as variables in the upstream repository.
- **Local run:** `--dart-define-from-file=instance.json`. Git ignores `instance.json`. `things/instance.example.json` is the template. The VS Code and IntelliJ run configurations pass the file.

**Startup guard for the Firebase project.** `things/lib/global/firebase_options.dart` is generated and committed, so it cannot be made neutral: a fresh clone would not compile. A fork that skips `flutterfire configure` would otherwise read and write the author's project. Before `Firebase.initializeApp`, `main.dart` calls `FirebaseProjectCheck.evaluate`. If `FIREBASE_PROJECT_ID` is missing, or differs from the project in `firebase_options.dart`, the app shows `InstanceNotConfiguredApp` (a localized screen) and never touches Firebase. The guard reads only the options of the current platform. The deploy workflow runs the same comparison on the web options before it builds (`adr/0004-fork-portable-deployment-pipeline.md`).

**Rejected alternatives:**

- Keep the author's values committed in `app_config.dart`. Rejected because every fork then ships the author's name, links, and admin user id until its owner finds and changes them.
- Inject the author's values from the workflow only when `github.repository` is the upstream repository. Rejected because the values would still sit in the tree of every fork.

## Consequences

**Positive:**

- A fork ships no value of another instance. A missing value turns its feature off instead of showing a wrong one.
- `things/README.md` ("Instance values") lists every value in one table.

**Trade-offs and follow-up:**

- Every local run and build must pass the define file. Without it, the app shows the "not configured" screen.
- Tests run without defines, so every value is off in tests. A test that needs a value must call the pure helpers (`optionalValue`, `parseIdList`) or pass inputs directly.
- Add a new instance value as a define here, in the workflow, in `instance.example.json`, and in the README table. Never put a real secret here: every value ships to the client.
- The mobile and desktop application ids still name the author. Things deploys only the web app, so they stay as they are. `things/README.md` documents them.
