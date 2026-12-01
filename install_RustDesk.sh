#!/usr/bin/env bash
set -Eeuo pipefail

usage() {
  printf 'Usage: %s [--version VERSION]\n' "$0"
  printf '%s\n' "Install the latest stable release by default, or select a release with --version."
}

requested_version=
while (( $# > 0 )); do
  case "$1" in
    --version)
      if (( $# < 2 )) || [[ -z "$2" ]]; then
        printf '%s\n' "--version requires a release version." >&2
        usage >&2
        exit 2
      fi
      requested_version=$2
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'Unknown option: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ -n "$requested_version" && ! "$requested_version" =~ ^[0-9]+(\.[0-9]+){1,3}([.-][[:alnum:].-]+)?$ ]]; then
  printf 'Invalid RustDesk version: %s\n' "$requested_version" >&2
  exit 2
fi

if (( EUID == 0 )); then
  printf '%s\n' "Run this script as a regular user; do not run it with sudo." >&2
  exit 1
fi

if ! command -v curl >/dev/null 2>&1 || ! command -v sudo >/dev/null 2>&1; then
  printf '%s\n' "curl and sudo are required to install RustDesk." >&2
  exit 1
fi

if [[ ! -r /etc/os-release ]]; then
  printf '%s\n' "Cannot identify this distribution: /etc/os-release is missing." >&2
  exit 1
fi

distro_id=$(awk -F= '$1 == "ID" {gsub(/"/, "", $2); print tolower($2); exit}' /etc/os-release)
distro_like=$(awk -F= '$1 == "ID_LIKE" {gsub(/"/, "", $2); print tolower($2); exit}' /etc/os-release)
architecture=$(uname -m)

case "$architecture" in
  x86_64|aarch64)
    ;;
  *)
    printf 'Unsupported architecture: %s. Supported: x86_64 and aarch64.\n' "$architecture" >&2
    exit 1
    ;;
esac

# Prefer Fedora-family packages so Nobara uses the native RPM build.
case " $distro_id $distro_like " in
  *" fedora "*|*" nobara "*|*" rhel "*|*" rocky "*|*" almalinux "*|*" centos "*)
    package_type=rpm
    package_manager=dnf
    ;;
  *" debian "*|*" ubuntu "*|*" linuxmint "*|*" pop "*)
    package_type=deb
    package_manager=apt
    ;;
  *)
    printf 'Unsupported distribution: %s (ID_LIKE=%s). Supported: Fedora/Nobara/RHEL and Debian/Ubuntu.\n' \
      "${distro_id:-unknown}" "${distro_like:-none}" >&2
    exit 1
    ;;
esac

if [[ -n "$requested_version" ]]; then
  release_endpoint="https://api.github.com/repos/rustdesk/rustdesk/releases/tags/$requested_version"
else
  release_endpoint=https://api.github.com/repos/rustdesk/rustdesk/releases/latest
fi

if ! release_json=$(curl -fsSL "$release_endpoint"); then
  if [[ -n "$requested_version" ]]; then
    printf 'Could not find RustDesk release version %s.\n' "$requested_version" >&2
  else
    printf '%s\n' "Could not retrieve the latest stable RustDesk release." >&2
  fi
  exit 1
fi
version=$(sed -n 's/^[[:space:]]*"tag_name":[[:space:]]*"\([^"]*\)".*/\1/p' <<< "$release_json" | head -n 1)
if [[ -z "$version" ]]; then
  printf '%s\n' "Could not determine the latest stable RustDesk release." >&2
  exit 1
fi

if [[ "$package_type" == rpm ]]; then
  package_name="rustdesk-${version}-0.${architecture}.rpm"
else
  package_name="rustdesk-${version}-${architecture}.deb"
fi

download_url="https://github.com/rustdesk/rustdesk/releases/download/${version}/${package_name}"
temp_dir=$(mktemp -d)
trap 'rm -rf "$temp_dir"' EXIT
package_path="$temp_dir/$package_name"

printf 'Downloading RustDesk %s for %s (%s)...\n' "$version" "$distro_id" "$architecture"
curl -fL "$download_url" -o "$package_path"

if [[ "$package_manager" == dnf ]]; then
  sudo dnf install -y "$package_path"
else
  sudo apt-get update
  sudo apt-get install -y "$package_path"
fi

printf 'RustDesk %s was installed successfully.\n' "$version"
