# Release the CLI as checksummed binaries with per-user install scripts

## Context

The `things` CLI (`packages/things_cli/`, ADR 0013) compiles to one native executable with `dart compile exe`. Before this decision, a person needed the Dart SDK to build it. The owner runs it on an ARM Linux server and on desktops, and other people deploy their own fork. The repository is private today and becomes public later.

`dart compile exe` cross-compiles only to Linux (`--target-os linux --target-arch arm64|x64`). Windows and macOS executables need a runner of that system.

**Rejected alternatives:**

- Publish to pub.dev (`dart pub global activate`): rejected because the person still needs the Dart SDK, and the CLI depends on `things_core` by path.
- Commit a version file or bump `pubspec.yaml` from CI: rejected by ADR 0005.
- A native arm64 Linux runner: rejected because the cross-compilation from the x64 runner gives the same binary, and arm64 runners are not available on every plan.
- Install to a system folder (`/usr/local/bin`, `Program Files`): rejected because it needs admin rights.

## Decision

- **Release workflow.** `.github/workflows/cli-release.yml` runs on a push to `main` that changes `packages/**`, and on manual dispatch from `main`. It runs `packages/check.sh`, builds the 4 executables, and publishes one GitHub Release with them and `checksums.txt` (SHA-256, `sha256sum` format).
- **Targets and asset names.** `things-linux-x64` and `things-linux-arm64` (cross-compiled on `ubuntu-latest`), `things-windows-x64.exe` (`windows-latest`), and `things-macos-arm64` (`macos-latest`, Apple silicon). Keep these names stable: the install scripts build them from the OS and the architecture.
- **Toolchain.** Each build job installs Flutter from `things/.fvmrc` (ADR 0011) and uses its bundled Dart SDK. So the CLI binaries, the package tests, and the app use one pinned toolchain.
- **Version.** The test job derives `<year>.<month day>.<run_number>` from `github.run_number` (ADR 0005). `dart compile exe -DTHINGS_VERSION=<version>` puts it into `cliVersion` (`lib/src/version.dart`), and `things --version` prints it. A build without the define prints `dev`. The tag is `cli-v<version>`.
- **Permissions.** The workflow default is `contents: read`. Only the release job has `contents: write`, to create the tag and the release with the default `GITHUB_TOKEN`. It uses `--repo "$GITHUB_REPOSITORY"`, so a fork publishes to itself with no secret and no change.
- **Install scripts.** `packages/things_cli/install.sh` (POSIX sh, Linux and macOS) and `install.ps1` (Windows PowerShell 5.1+). Each script downloads one asset and `checksums.txt`, verifies the checksum, and only then moves the binary into a per-user folder (`~/.local/bin`, `%LOCALAPPDATA%\Programs\things`). A second run replaces the binary in place. The scripts never ask for admin rights. They take the repository as a parameter (default `guplem/Things`), so a fork works. When the anonymous download fails (a private repository answers 404), they fall back to `gh release download` with the person's own `gh` login.
- **Checks.** `.github/workflows/cli-install-checks.yml` runs on pull requests that change `packages/**` or the CLI workflows. It lints the scripts (shellcheck, PSScriptAnalyzer) and runs a smoke test on Linux and Windows: build, serve on a local web server, install with the script, run `things --version` and `things --help`, update, and refuse a wrong checksum. It is not a required check, so the `analyze-and-test` ruleset needs no change (ADR 0013).

## Consequences

**Positive:**

- A person installs or updates `things` with one command and no Dart SDK.
- Every binary is verified against `checksums.txt` before it replaces the old one.
- Forks get their own releases from the same workflow, with no setup.

**Trade-offs and follow-up:**

- `checksums.txt` comes from the same release as the binaries, so it detects a broken or changed download, not a compromised release. Signed releases (for example artifact attestations) are a possible later step.
- The binaries are not code-signed. macOS does not block a file that `curl` downloads, but a browser download gets the quarantine flag. Windows SmartScreen can warn about a browser download.
- There is no Intel macOS binary. Add a `macos-13`-class runner to the matrix if someone needs it.
- A re-run of a release run reuses its run number, so `gh release create` fails when that release already exists. Start a new run instead.
- Every push to `main` that changes `packages/**` makes a new release, also for a change to `things_core` only. The releases are cheap, and `things_core` changes the CLI behaviour too.
