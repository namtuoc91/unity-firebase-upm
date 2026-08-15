#!/usr/bin/env bash
# Publishes each mirrored Firebase UPM module as the root of its own
# release/<module> branch, via `git subtree split`, so consumer Unity
# projects can install it directly as a UPM git package:
#   "com.google.firebase.analytics": "https://github.com/<org>/<repo>.git#release/analytics"
#
# Must run against a commit where firebase_upm/Assets/Firebase/<Module>
# already contains the synced package (see sync-firebase-packages.sh).
set -euo pipefail

ROOT_PREFIX="firebase_upm/Assets/Firebase"

# folder_name:branch_name
# EDM4U is not mirrored here — consumers get it from Google's own scoped registry.
BRANCHES=(
  "App:release/app"
  "Analytics:release/analytics"
  "Crashlytics:release/crashlytics"
  "RemoteConfig:release/remote-config"
)

for entry in "${BRANCHES[@]}"; do
  IFS=':' read -r folder branch <<< "$entry"
  prefix="${ROOT_PREFIX}/${folder}"

  echo "== Publishing ${prefix} -> ${branch} =="
  split_sha="$(git subtree split --prefix="$prefix" HEAD)"
  git push origin "${split_sha}:refs/heads/${branch}" --force
done

echo "Published release branches: ${BRANCHES[*]}"
