#!/usr/bin/env bash
# Extract test dependencies without installing or launching OBS.
set -euo pipefail

destination="${1:?Usage: prepare-audio-deps.sh NEW_DIRECTORY [OBS_VERSION]}"
version="${2:-32.1.0}"

case "$(uname -m)" in
  arm64) architecture=Apple ;;
  x86_64) architecture=Intel ;;
  *) echo 'Only macOS arm64 and x86_64 are supported' >&2; exit 1 ;;
esac

case "$version-$architecture" in
  32.1.0-Apple) digest=a5dc3507be161becef5cad8112c4acd168cbc37c80fc186b66ed453b7e9f4fc5 ;;
  32.1.0-Intel) digest=a7dfd507bb04ace769e7a813a97d9f994fd79cdc5507b794b5bf1f32bdcd502e ;;
  33.1.0-Apple) digest=c881f919b9f5e44f5021828828f519ee7d08f4a1b3bf86a42c5495f306aa33a2 ;;
  33.1.0-Intel) digest=44f0ffbff2dab3c8f77360498943d6fcb7c608a9f501298dc10e55727794dfa3 ;;
  *) echo "Only OBS 32.1.0 and 33.1.0 are supported, not $version" >&2; exit 1 ;;
esac

case "$version" in
  32.1.0) commit=5533a277e4400203b50114c993f89878d50a27b9 ;;
  33.1.0) commit=5c7e065d5724090b2f13a6d271f3cc4236b8e6b8 ;;
esac

mkdir "$destination"
destination="$(cd "$destination" && pwd)"
scratch="$(mktemp -d)"
mounted=false
cleanup() {
  if "$mounted"; then
    hdiutil detach "$scratch/mount"
  fi
  rm -rf "$scratch"
}
trap cleanup EXIT

curl --fail --location --max-time 300 \
  "https://github.com/obsproject/obs-studio/releases/download/${version}/OBS-Studio-${version}-macOS-${architecture}.dmg" \
  --output "$scratch/obs.dmg"
printf '%s  %s\n' "$digest" "$scratch/obs.dmg" | shasum -a 256 --check
hdiutil attach -readonly -nobrowse -mountpoint "$scratch/mount" "$scratch/obs.dmg"
mounted=true
cp -R "$scratch/mount/OBS.app/Contents/Frameworks" "$destination/Frameworks"
hdiutil detach "$scratch/mount"
mounted=false

curl --fail --location --max-time 120 \
  "https://github.com/obsproject/obs-studio/archive/${commit}.tar.gz" \
  --output "$scratch/obs-source.tar.gz"
mkdir "$destination/obs-studio-sources"
tar -xf "$scratch/obs-source.tar.gz" -C "$destination/obs-studio-sources" --strip-components=1
curl --fail --location --max-time 120 \
  https://github.com/simd-everywhere/simde/archive/refs/tags/v0.8.2.tar.gz \
  --output "$scratch/simde.tar.gz"
tar -xf "$scratch/simde.tar.gz" -C "$destination"
cat > "$destination/obsconfig.h" <<'HEADER'
#pragma once
#define OBS_RELEASE_CANDIDATE 0
#define OBS_BETA 0
HEADER
