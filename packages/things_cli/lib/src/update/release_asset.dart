import "dart:ffi";

/// The name of the release binary for [abi], as the release workflow names it, or null when no release is built for it.
String? releaseAssetFor(Abi abi) => switch (abi) {
  Abi.linuxX64 => "things-linux-x64",
  Abi.linuxArm64 => "things-linux-arm64",
  Abi.windowsX64 => "things-windows-x64.exe",
  Abi.macosArm64 => "things-macos-arm64",
  _ => null,
};
