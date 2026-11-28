/// The version of this build of `things`.
///
/// The release workflow (`.github/workflows/cli-release.yml`) sets it with `dart compile exe -D THINGS_VERSION=<version>`,
/// from the run number (adr/0005). A build without the define (`dart run`, `dart test`, a local compile) is `dev`.
const String cliVersion = String.fromEnvironment("THINGS_VERSION", defaultValue: "dev");

/// The GitHub repository whose releases `things update` installs, in the form owner/name.
///
/// The release workflow sets it with `-D THINGS_REPO=<the repository that builds the release>`, so the binary of a fork
/// updates from that fork. `things update --repo` overrides it.
const String cliRepository = String.fromEnvironment("THINGS_REPO", defaultValue: "guplem/Things");
