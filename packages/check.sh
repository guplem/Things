#!/usr/bin/env bash
# Runs the checks of every pure-Dart package under packages/: codegen (when the package uses build_runner),
# format check, `dart analyze`, and `dart test`.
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
    # A package with generated models (dart_mappable) regenerates them before analyze and tests, like the app does.
    if grep -q "build_runner" pubspec.yaml; then
      dart run build_runner build
    fi
    # Generated files (*.mapper.dart) keep the line width of their generator, so the format check skips them.
    find . -name "*.dart" ! -name "*.mapper.dart" ! -path "./.dart_tool/*" -print0 | xargs -0 dart format --output=none --set-exit-if-changed
    # --fatal-infos makes lint infos fail, like `flutter analyze` does for the app.
    dart analyze --fatal-infos
    dart test
  )
done
