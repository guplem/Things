---
name: verify-project
description: Verify the Things Flutter app by running codegen, localizations, analyze, and tests in the right order. Use after changing code and before creating a PR.
---

# Verify the Things app

All commands run from `things/`.

| Step | Command | Run when |
|---|---|---|
| 1 | `flutter pub get` | Dependencies changed, or fresh clone |
| 2 | `dart run build_runner build --delete-conflicting-outputs` | Models (`*_fs.dart`) or routes (`lib/router/app_router.dart`) changed, or fresh clone |
| 3 | `flutter gen-l10n` | `lib/l10n/app_*.arb` changed, or fresh clone |
| 4 | `flutter analyze` | Always. Expect `No issues found!` |
| 5 | `flutter test` | Always. Expect `All tests passed!` |

A fresh clone does not compile until steps 1-3 have run.

Skip a step only when its trigger clearly did not happen. When in doubt, run the full sequence: it is cheap and order-safe.

If analyze or tests fail on code you did not touch, report it; do not "fix" unrelated code to make the run pass.
