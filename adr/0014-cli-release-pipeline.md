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
- **Version.** The test job derives `<year>.<month day>.<run_number>` from `github.run_number` (ADR 0005). `dart compile exe -DTHINGS_VERSION=<version>` puts it into `cliVersion` (`lib/src/version.dart`), and `things --version` prints it. A build without the define prints `dev`. The tag is `cli-v<version>`. The build also passes `-DTHINGS_REPO=$GITHUB_REPOSITORY` into `cliRepository`, so a binary knows the repository that released it.
- **Permissions.** The workflow default is `contents: read`. Only the release job has `contents: write`, to create the tag and the release with the default `GITHUB_TOKEN`. It uses `--repo "$GITHUB_REPOSITORY"`, so a fork publishes to itself with no secret and no change.
- **Install scripts.** `packages/things_cli/install.sh` (POSIX sh, Linux and macOS) and `install.ps1` (Windows PowerShell 5.1+). Each script downloads one asset and `checksums.txt`, verifies the checksum, and only then moves the binary into a per-user folder (`~/.local/bin`, `%LOCALAPPDATA%\Programs\things`). A second run replaces the binary in place. The scripts never ask for admin rights. They take the repository as a parameter (default `guplem/Things`), so a fork works. When the anonymous download fails (a private repository answers 404), they fall back to `gh release download` with the person's own `gh` login.
- **Self-update.** `things update` (`lib/src/commands/update_command.dart`) does in Dart what the install scripts do, with the same guarantees.
  - It finds the newest tag from the redirect of `github.com/<repo>/releases/latest`, which has no API rate limit. It downloads the asset of this OS and architecture (`dart:ffi` `Abi.current()`) and `checksums.txt`, and verifies the SHA-256 before it writes anything. The checksum comes from the same release as the binary, so it detects a broken download, not a compromised release: it is not a signature.
  - It updates from `cliRepository`, so a fork's binary updates from the fork. `--repo` overrides it.
  - It checks every value that reaches a URL or a `gh` argument before use: a version is digits and dots, a repository is `owner/name` that does not start with `-`, and a tag from the redirect or from `gh` passes the same version check. It also puts `--` before the tag in `gh` calls. `--base-url` must use `https`, except `http` for `localhost` and `127.0.0.1`, like `login --instance`.
  - For a private repository, it falls back to the person's own `gh` (`gh release view`, then `gh release download --output -`), like the scripts. It never handles a GitHub token itself.
  - It writes the new binary next to the old one and renames it over the old one. On Windows, a running `.exe` cannot be overwritten, only renamed, so it renames the old one to `<name>.old` first and deletes it at the next run.
  - A `dev` build refuses to update itself. It never asks for admin rights.
  - At the end it runs the **new** binary with `agent-skill --refresh` for the configuration folder in use. That rewrites the skill folders that `agent-skill --out` recorded in `agent-skills.json` in the same configuration folder.
  - The install scripts stay the only way to install the first time.
- **Checks.** `.github/workflows/cli-install-checks.yml` runs on pull requests that change `packages/**` or the CLI workflows. It lints the scripts (shellcheck, PSScriptAnalyzer) and runs a smoke test on Linux and Windows: build, serve on a local web server, install with the script, run `things --version` and `things --help`, update, and refuse a wrong checksum. Then the installed binary runs `things update --base-url` against a newer build on the same server. It must end on the newer version, rewrite its remembered skill folder, change nothing on a second run (on Windows, it must also delete the old `.exe` that it left aside), and refuse a wrong checksum. It is not a required check, so the `analyze-and-test` ruleset needs no change (ADR 0013).

## Consequences

**Positive:**

- A person installs `things` with one command and no Dart SDK, and updates it, and the skills of one configuration folder, with `things update`.
- Every binary is verified against `checksums.txt` before it replaces the old one.
- Forks get their own releases from the same workflow, with no setup.

**Trade-offs and follow-up:**

- `checksums.txt` comes from the same release as the binaries, so it detects a broken or changed download, not a compromised release. Signed releases (for example artifact attestations) are a possible later step.
- The binaries are not code-signed. macOS does not block a file that `curl` downloads, but a browser download gets the quarantine flag. Windows SmartScreen can warn about a browser download.
- `things update` refreshes the skills of one configuration folder only. Two assistants with two folders need one `things agent-skill --refresh --config-dir` for the other folder.
- There is no Intel macOS binary. Add a `macos-13`-class runner to the matrix if someone needs it.
- A re-run of a release run reuses its run number, so `gh release create` fails when that release already exists. Start a new run instead.
- Every push to `main` that changes `packages/**` makes a new release, also for a change to `things_core` only. The releases are cheap, and `things_core` changes the CLI behaviour too.
