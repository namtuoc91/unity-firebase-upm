#!/usr/bin/env bash
# Downloads official Firebase Unity SDK UPM (.tgz) packages from Google's
# package registry and unpacks them into firebase_upm/Assets/Firebase/<Module>.
#
# Source: https://developers.google.com/unity/archive
# URL pattern: https://dl.google.com/games/registry/unity/<package-id>/<package-id>-<version>.tgz
set -euo pipefail

FIREBASE_VERSION="${FIREBASE_VERSION:-13.15.0}"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEST_ROOT="$ROOT_DIR/firebase_upm/Assets/Firebase"
REGISTRY="https://dl.google.com/games/registry/unity"

# folder_name:package_id:version
# EDM4U (com.google.external-dependency-manager) is intentionally NOT mirrored
# here — consumers add it themselves via Google's own scoped registry.
MODULES=(
  "App:com.google.firebase.app:${FIREBASE_VERSION}"
  "Analytics:com.google.firebase.analytics:${FIREBASE_VERSION}"
  "Crashlytics:com.google.firebase.crashlytics:${FIREBASE_VERSION}"
  "RemoteConfig:com.google.firebase.remote-config:${FIREBASE_VERSION}"
)

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

for entry in "${MODULES[@]}"; do
  IFS=':' read -r folder pkg_id version <<< "$entry"
  url="${REGISTRY}/${pkg_id}/${pkg_id}-${version}.tgz"
  dest="${DEST_ROOT}/${folder}"
  archive="${TMP_DIR}/${folder}.tgz"
  extract_dir="${TMP_DIR}/${folder}"

  echo "== ${pkg_id} ${version} -> Assets/Firebase/${folder} =="
  curl -fsSL "$url" -o "$archive"

  mkdir -p "$extract_dir"
  tar -xzf "$archive" -C "$extract_dir"

  rm -rf "$dest"
  mkdir -p "$dest"
  # Google's tgz packages always unpack into a top-level "package/" dir,
  # already containing package.json plus Unity .meta files.
  cp -a "${extract_dir}/package/." "$dest/"

  # This mirror targets mobile (Android/iOS) only. Strip the desktop
  # Editor/Standalone (x86_64) native plugins — they're not needed for
  # mobile builds and some exceed GitHub's 100MB per-file push limit.
  find "$dest" -depth -type d -iname "x86_64" -print0 | while IFS= read -r -d '' d; do
    rm -rf "$d" "${d}.meta"
  done
done

echo "Synced Firebase UPM modules (firebase=${FIREBASE_VERSION})."
