# Pin the Flutter version that CI installs

## Context

Both workflows (`.github/workflows/pull-request-checks.yml` and `.github/workflows/automatic-deployment.yml`) install Flutter with `subosito/flutter-action@v2`. They used `channel: "stable"` with no version, so every run installed the newest stable release.

Flutter 3.50.1 became stable and deprecated `package:flutter/material.dart` in favour of `package:material_ui/material_ui.dart`. `flutter analyze` then reported 118 `deprecated_member_use` infos on unchanged `main` and failed. That red check blocked every pull request and the production deploy (issue #49). A Flutter release outside the repo broke CI with no change inside the repo.

**Rejected alternatives:**

- Keep the floating `stable` channel and fix each break when it happens. Rejected: a new Flutter release can block all merges at any time, and the fix is not planned work.
- Hide `deprecated_member_use` in `things/analysis_options.yaml`. Rejected: it weakens the lints for the whole app and hides future deprecations too.
- Put the version in a repository variable. Rejected: the Flutter version is a fact about the code, not a per-fork setting (see `0004-fork-portable-deployment-pipeline.md`), so it belongs in a tracked file that changes in the same pull request as the code.

## Decision

- `things/.fvmrc` holds the one pinned Flutter version, for example `{"flutter": "3.47.9"}`. The file uses the FVM (Flutter Version Management) format, so a developer who uses FVM gets the same version locally.
- Every workflow that installs Flutter reads it with `flutter-version-file: things/.fvmrc`: the two named above, and the CLI workflows `cli-release.yml` and `cli-install-checks.yml` (`0014-cli-release-pipeline.md`). They use its bundled Dart SDK. No workflow names a Flutter version or channel directly.
- The pinned version is the newest stable release on which `flutter pub get`, the format check, `flutter analyze`, `flutter test`, and `flutter build web` all pass.
- A human bumps the pin through a pull request. The `analyze-and-test` check on that pull request proves the new version. No automation bumps the pin or pushes to `main` (see `0005-ci-never-commits-back-to-main.md`).

## Consequences

**Positive:**

- A new Flutter release cannot break CI on its own. CI changes only when a pull request changes `things/.fvmrc`.
- A version bump is one edit in one file, and the pull request checks test it before it reaches the deploy.

**Trade-offs and follow-up:**

- The app does not get Flutter fixes until someone bumps the pin. Bump it on purpose and regularly.
- The pin is 3.47.9 until the migration to `material_ui` (issue #50). That issue raises the pin to a 3.50+ stable release, then updates this ADR.
- `flutter-version-file` with a `.fvmrc` file needs `jq` on the runner. GitHub's `ubuntu-latest` runners include it.
