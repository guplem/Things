/// The version of this build of `things`.
///
/// The release workflow (`.github/workflows/cli-release.yml`) sets it with `dart compile exe -D THINGS_VERSION=<version>`,
/// from the run number (adr/0005). A build without the define (`dart run`, `dart test`, a local compile) is `dev`.
const String cliVersion = String.fromEnvironment("THINGS_VERSION", defaultValue: "dev");
