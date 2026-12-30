# ZIDAVO Android — test build procedure

Status: preparation only. Preflight run 52750855492 passed on 2026-12-30. No native package exists yet.

## Required before generation
- Confirm an Android application ID owned by the publisher. Do not guess or reserve one here.
- Use the published manifest: https://mircea89stefanutz-commits.github.io/manifest.webmanifest
- Use an isolated working directory, not the public web root.
- Install Node.js 22, a supported JDK and Android SDK. Record exact tool versions.
- Install Bubblewrap: npm install --global @bubblewrap/cli

## Generate
Run in a terminal with Android tooling available:
```sh
mkdir -p android-test
cd android-test
bubblewrap init --manifest=https://mircea89stefanutz-commits.github.io/manifest.webmanifest
```

Bubblewrap init is interactive. Enter the verified application ID and confirm the manifest-derived values. Do not use production signing credentials for this test. Never commit a keystore or password.

## Build unsigned test artifacts
```sh
bubblewrap build --skipSigning
```

Do not skip PWA validation unless recording a specific failure for investigation. Inspect the generated APK/AAB paths and package metadata. If an installable test is needed, sign only with a disposable test key on a secure device; do not confuse it with a release signing key. Verify the actual signing fingerprint before Digital Asset Links.

## Test gates
- Real Android device: registration, login, recovery, sign-out.
- Jobs, offers, private chat and unread indicators with test accounts.
- Back navigation, external links, keyboard and rotation.
- Offline/reconnect and service worker update.
- Confirm whether the app falls back to a browser Custom Tab before verified Digital Asset Links.
- Record tool versions, package ID, build hash, device model, OS version and results.
- No release, upload, or store submission from this procedure.

Official references: https://github.com/GoogleChromeLabs/bubblewrap/blob/main/packages/cli/README.md and https://developer.chrome.com/docs/android/trusted-web-activity/quick-start
