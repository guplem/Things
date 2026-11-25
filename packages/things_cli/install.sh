#!/bin/sh
# Installs or updates the `things` command-line program on Linux and macOS.
#
#   curl -fsSL https://raw.githubusercontent.com/guplem/Things/main/packages/things_cli/install.sh | sh
#   curl -fsSL .../install.sh | sh -s -- --version 2026.1125.12 --repo you/Things
#
# The script downloads one release binary and checksums.txt, verifies the SHA-256 checksum,
# and only then moves the binary into the install folder. It never uses sudo.
# Options (each one also has an environment variable):
#   --version <v>   THINGS_VERSION       A release version (2026.1125.12 or cli-v2026.1125.12). Default: the newest release.
#   --repo <o/r>    THINGS_REPO          The GitHub repository that publishes the releases. Default: guplem/Things.
#   --dir <folder>  THINGS_INSTALL_DIR   The install folder. Default: ~/.local/bin.
#   --base-url <u>  THINGS_BASE_URL      A folder URL that holds the binaries and checksums.txt, instead of GitHub (CI smoke test).
set -eu

repo="${THINGS_REPO:-guplem/Things}"
version="${THINGS_VERSION:-}"
install_dir="${THINGS_INSTALL_DIR:-${HOME}/.local/bin}"
base_url="${THINGS_BASE_URL:-}"

fail() {
  printf 'things install: %s\n' "$1" >&2
  exit 1
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --version) [ "$#" -ge 2 ] || fail "--version needs a value."; version="$2"; shift 2 ;;
    --repo) [ "$#" -ge 2 ] || fail "--repo needs a value."; repo="$2"; shift 2 ;;
    --dir) [ "$#" -ge 2 ] || fail "--dir needs a value."; install_dir="$2"; shift 2 ;;
    --base-url) [ "$#" -ge 2 ] || fail "--base-url needs a value."; base_url="$2"; shift 2 ;;
    -h | --help)
      printf 'Usage: install.sh [--version <v>] [--repo <owner/repo>] [--dir <folder>] [--base-url <url>]\n'
      exit 0
      ;;
    *) fail "unknown option: $1" ;;
  esac
done

# The release tags are cli-v<version>; accept the version with or without the prefix.
version="${version#cli-v}"
tag=""
[ -n "$version" ] && tag="cli-v${version}"

case "$(uname -s)" in
  Linux) os="linux" ;;
  Darwin) os="macos" ;;
  *) fail "this script supports Linux and macOS. On Windows, use install.ps1." ;;
esac
case "$(uname -m)" in
  x86_64 | amd64) arch="x64" ;;
  aarch64 | arm64) arch="arm64" ;;
  *) fail "no release binary for the architecture $(uname -m)." ;;
esac
# The release builds no Intel macOS binary.
[ "$os-$arch" = "macos-x64" ] && fail "no release binary for macOS on Intel (x64). Build it from source: see packages/things_cli/README.md."
asset="things-${os}-${arch}"

command -v curl >/dev/null 2>&1 || fail "curl is required."
if command -v sha256sum >/dev/null 2>&1; then
  sha256() { sha256sum "$1" | cut -d ' ' -f 1; }
elif command -v shasum >/dev/null 2>&1; then
  sha256() { shasum -a 256 "$1" | cut -d ' ' -f 1; }
else
  fail "sha256sum or shasum is required to verify the download."
fi

work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT
trap 'exit 130' INT TERM

# Downloads the asset and checksums.txt into work_dir. Returns non-zero when a download fails.
download_with_curl() {
  if [ -n "$base_url" ]; then
    url="${base_url%/}"
  elif [ -n "$tag" ]; then
    url="https://github.com/${repo}/releases/download/${tag}"
  else
    url="https://github.com/${repo}/releases/latest/download"
  fi
  curl -fsSL "${url}/${asset}" -o "${work_dir}/${asset}" && curl -fsSL "${url}/checksums.txt" -o "${work_dir}/checksums.txt"
}

# A private repository answers 404 to an anonymous download, so try the GitHub CLI with the person's own login.
download_with_gh() {
  command -v gh >/dev/null 2>&1 || return 1
  gh auth status >/dev/null 2>&1 || return 1
  # With no tag, gh downloads the latest release.
  gh release download ${tag:+"$tag"} --repo "$repo" --pattern "$asset" --pattern checksums.txt --dir "$work_dir" --clobber
}

printf 'Downloading %s %s from %s...\n' "$asset" "${version:-(newest)}" "${base_url:-$repo}"
if ! download_with_curl; then
  if [ -n "$base_url" ]; then
    fail "the download from $base_url failed."
  fi
  printf 'The public download failed. Trying the GitHub CLI (gh), for a private repository...\n'
  rm -f "${work_dir}/${asset}" "${work_dir}/checksums.txt"
  if ! download_with_gh; then
    fail "the download failed. Check the version and the repository ($repo). If the repository is private, install the GitHub CLI (https://cli.github.com) and run 'gh auth login', then run this script again."
  fi
fi

expected="$(awk -v name="$asset" '$2 == name || $2 == "*" name { print $1 }' "${work_dir}/checksums.txt")"
[ -n "$expected" ] || fail "checksums.txt has no line for $asset."
actual="$(sha256 "${work_dir}/${asset}")"
[ "$expected" = "$actual" ] || fail "the checksum of $asset does not match (expected $expected, got $actual). Nothing was installed."

mkdir -p "$install_dir"
chmod 755 "${work_dir}/${asset}"
# Copy next to the target, then rename: the rename is atomic, so a running `things` or a failed copy never leaves half a file.
cp "${work_dir}/${asset}" "${install_dir}/.things.new"
mv -f "${install_dir}/.things.new" "${install_dir}/things"
printf 'Installed %s\n' "$("${install_dir}/things" --version 2>/dev/null || echo things)"
printf 'Location: %s/things\n' "$install_dir"

case ":${PATH}:" in
  *":${install_dir}:"*) ;;
  *)
    printf '\n%s is not on your PATH. Add this line to your shell profile (~/.profile, ~/.bashrc or ~/.zshrc), then open a new terminal:\n' "$install_dir"
    # The $PATH stays literal on purpose: the person pastes this line into a profile.
    # shellcheck disable=SC2016
    printf '  export PATH="%s:$PATH"\n' "$install_dir"
    ;;
esac
