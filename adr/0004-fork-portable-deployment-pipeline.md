# Fork-portable Firebase deployment pipeline

## Context

`.github/workflows/automatic-deployment.yml` and Firebase's own config files hardcoded one specific Firebase project and its specific hosting sites: `things/.firebaserc` bound project id `things-7529c` as the default and mapped hosting targets `default`, `thingsapp`, `whatisnext` to specific site ids; `things/firebase.json`'s `hosting` key had one array entry per target, each duplicating the same headers/rewrites; the workflow authenticated to Firebase with a project-specific secret name (`FIREBASE_SERVICE_ACCOUNT_THINGS_7529C`) and ran `firebase deploy` with no `--project` flag, relying on the committed `.firebaserc` default. `things/android/app/google-services.json` and the iOS/macOS `GoogleService-Info.plist` files were committed too, each bound to that same project. None of this could be pointed at a different Firebase project without editing tracked files and a hardcoded secret name inside the workflow YAML itself.

Separately, both this workflow and `.github/workflows/readme-index.yml` finish by committing and pushing a change back to `main` (a version bump, a regenerated README index). GitHub's default `GITHUB_TOKEN` is read-only on forked repositories, so both push steps fail on a fork unless the workflow explicitly grants write access.

## Decision

The deploy workflow takes the Firebase project and hosting sites from GitHub repository configuration instead of tracked files:

- Repo variable `FIREBASE_PROJECT_ID` (required) is passed as `--project ${{ vars.FIREBASE_PROJECT_ID }}` to `firebase deploy`.
- Repo variable `FIREBASE_HOSTING_SITES` (optional, comma-separated site ids) is passed to `things/deploy/generate-hosting-config.sh`, which rewrites `firebase.json`'s `hosting` key from its one template object into one entry per listed site. With the variable unset, `firebase.json` keeps deploying to the project's default site.
- Repo secret `FIREBASE_SERVICE_ACCOUNT` (a generic name, replacing the project-specific `FIREBASE_SERVICE_ACCOUNT_THINGS_7529C`) authenticates the deploy.
- A "Check deployment configuration" step runs first and fails the workflow with an actionable `::error::` message when `FIREBASE_PROJECT_ID` or `FIREBASE_SERVICE_ACCOUNT` is missing, instead of letting the Firebase deploy step fail later with a less obvious error.

`things/.firebaserc`, `things/android/app/google-services.json`, `things/ios/Runner/GoogleService-Info.plist`, and `things/macos/Runner/GoogleService-Info.plist` are gitignored instead of committed; each deployment regenerates them for its own Firebase project via the Firebase CLI / `flutterfire configure`. `things/lib/global/firebase_options.dart` stays committed: `main.dart` calls `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`, so the app cannot compile and run without it holding real values, and, like the four gitignored files, its values are project identifiers rather than exploitable secrets, so committing one deployment's copy is safe; a fork replaces it by re-running `flutterfire configure`.

Both `automatic-deployment.yml` and `readme-index.yml` declare a top-level `permissions: contents: write`, so their push-to-`main` steps work on forks whose default token would otherwise be read-only.

**Rejected alternative:** keep committing `.firebaserc` and the native Google config files with this deployment's real values, and ask forks to overwrite them. Rejected because every fork would carry a permanent diff from upstream in tracked files (harder to pull upstream fixes without conflicts), and nothing stops a future contributor's PR from reintroducing one deployment's bindings into another fork's tracked source, which is exactly what these four files were doing before this change.

## Consequences

**Positive:**

- A fork deploys to its own Firebase project by setting two repo variables and one repo secret, without editing `firebase.json`, `.firebaserc`, or the workflow file.
- Misconfiguration fails fast and loudly (the preflight step) instead of surfacing as an obscure Firebase CLI error partway through the workflow.

**Trade-offs and follow-up:**

- `generate-hosting-config.sh` requires `jq`, preinstalled on GitHub's `ubuntu-latest` runners but not guaranteed elsewhere; a self-hosted runner would need it installed.
- Local `firebase` CLI use still benefits from a `.firebaserc` (created via `firebase use`); it is now gitignored, so each developer sets it up once per clone instead of inheriting one from git.
