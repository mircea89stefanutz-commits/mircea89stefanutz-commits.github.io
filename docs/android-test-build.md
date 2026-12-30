# ZIDAVO Android — test build procedure

Status: First disposable Android debug APK built successfully on 2026-12-30. This is a test artifact, not a production release.

- Build run: https://github.com/mircea89stefanutz-commits/mircea89stefanutz-commits.github.io/actions/runs/52752665365
- Artifact: `zidavo-android-test-debug` (ZIP containing `zidavo-test-debug.apk`, SHA256SUMS and package metadata).
- Test-only package ID: `com.example.zidavo.test`.
- Verified APK metadata: version `1.0-test`, version code `1`, min SDK `24`, target SDK `36`.
- APK SHA-256: `44c7832f54e92d3e8f33b9edbc6e7546076c3674dc03bb33225c146982b939bb` (distinct from ZIP digest).
- Verified from successful build job 163273259210; not yet verified on a physical device.
- GitHub reports artifact expiration: 2027-01-06 12:46 UTC.
- CI preflight also passed. Physical-device testing and Digital Asset Links verification remain pending.
- Production application ID, signing key and store submission remain unresolved.

The successful CI build used an isolated GitHub runner and disposable Gradle debug signing. The manual procedure below remains an alternative, not a claim that the artifact was tested on a phone.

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
