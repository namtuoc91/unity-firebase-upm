# Firebase UPM Mirror

Pure mirror of Google's official Firebase Unity SDK packages, re-published as
installable Unity Package Manager (UPM) git packages. No wrapper code, no
custom API — just the unmodified official `.tgz` contents from Google.

This mirror targets **mobile (Android/iOS) only**. The desktop
Editor/Standalone native plugins that Google ships alongside each module
(`Firebase/Plugins/x86_64/`) are stripped out — they aren't needed for
mobile builds, and `App`'s `x86_64` binaries exceed GitHub's 100MB
per-file push limit. `scripts/sync-firebase-packages.sh` strips them
automatically on every sync, so they won't reappear on a version bump.

## Why this exists

Google's official UPM scoped registry for `com.google.*` packages
(`unityregistry-pa.googleapis.com`) has been closed to public/new access
since 2021. The only remaining first-party distribution channels are a local
`.tgz` download (`file:` path in `manifest.json`) or a `.unitypackage` import
— neither of which UPM's git-dependency mechanism can consume directly.
This repo re-hosts the same official `.tgz` contents on branches so other
Unity projects can install them with a plain git URL.

Source of the mirrored files: https://developers.google.com/unity/archive
(`https://dl.google.com/games/registry/unity/<package-id>/<package-id>-<version>.tgz`).
Content and licensing are Google's own — see each module's `LICENSE.md`.

## Modules mirrored here

| Folder         | Package ID                              | Release branch          | Yêu cầu thêm |
|----------------|------------------------------------------|--------------------------|--------------|
| `App`          | `com.google.firebase.app`                | `release/app`            | —            |
| `Analytics`    | `com.google.firebase.analytics`          | `release/analytics`      | `App`        |
| `Crashlytics`  | `com.google.firebase.crashlytics`        | `release/crashlytics`    | `App`        |
| `RemoteConfig` | `com.google.firebase.remote-config`      | `release/remote-config`  | `App`        |

`App` (core) is required by every other module.

`com.google.external-dependency-manager` (EDM4U) is **not** mirrored here —
it is added separately via Google's own scoped registry (e.g. OpenUPM's
mirror of it), not via this repo.

## Consuming from another Unity project

Add EDM4U through its own scoped registry, then add these to that project's
`Packages/manifest.json` (replace `<org>/<repo>` with this repository's
actual GitHub path):

```json
{
  "dependencies": {
    "com.google.external-dependency-manager": "1.2.186",
    "com.google.firebase.app": "https://github.com/<org>/<repo>.git#release/app",
    "com.google.firebase.analytics": "https://github.com/<org>/<repo>.git#release/analytics",
    "com.google.firebase.crashlytics": "https://github.com/<org>/<repo>.git#release/crashlytics",
    "com.google.firebase.remote-config": "https://github.com/<org>/<repo>.git#release/remote-config"
  },
  "scopedRegistries": [
    {
      "name": "OpenUPM (EDM4U)",
      "url": "https://package.openupm.com",
      "scopes": ["com.google.external-dependency-manager"]
    }
  ]
}
```

Import order matters the first time: External Dependency Manager → App →
the specific product packages.

## Updating to a newer Firebase version

Run the `Sync & Release Firebase UPM Packages` workflow
(`.github/workflows/firebase-upm-release.yml`) from the GitHub Actions tab,
providing the target `firebase_version` (all Firebase modules share one
version) and `edm4u_version` (versioned independently). It will:

1. Re-download the requested versions into `Assets/Firebase/<Module>`.
2. Commit the change to `main`.
3. Force-push each module's folder as the root of its `release/<module>`
   branch via `git subtree split`.

To do the same locally:

```bash
FIREBASE_VERSION=13.15.0 EDM4U_VERSION=1.2.186 bash scripts/sync-firebase-packages.sh
bash scripts/publish-release-branches.sh   # requires push access
```

## Note on repo size

`App` includes Google's Android `m2repository` (AAR/JAR binaries) and is
~230MB unpacked. Every version bump adds a new binary blob to `main`'s
history; consider periodic history squashing or Git LFS if this becomes a
problem.
