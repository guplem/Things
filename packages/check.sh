#!/usr/bin/env bash
# Runs the checks of every pure-Dart package under packages/: format check, `dart analyze`, and `dart test`.
# CI runs this script inside the required `analyze-and-test` job (.github/workflows/pull-request-checks.yml).
# A new package under packages/ gets the checks with no change to this script or to CI.
set -euo pipefail
cd "$(dirname "$0")"

for package in */; do
  [ -f "${package}pubspec.yaml" ] || continue
  echo "== ${package%/}"
  (
    cd "$package"
    dart pub get
    dart format --output=none --set-exit-if-changed .
    # --fatal-infos makes lint infos fail, like `flutter analyze` does for the app.
    dart analyze --fatal-infos
    dart test
  )
done
