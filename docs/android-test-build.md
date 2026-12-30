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

## Physical-device test checklist — APK 1.0-test

Status: NOT EXECUTED. CI success is not a device test. Use disposable test accounts and avoid real customer information.

| Test | Expected result | Actual |
|---|---|---|
| Install extracted debug APK | ZIDAVO Test opens | Pending |
| Launch and sign in | Session established | Pending |
| Home and job listings | Content loads and scrolls | Pending |
| Submit or respond to a test offer | Correct state shown | Pending |
| Private chat in both directions | Messages arrive and unread clears | Pending |
| Android back button | Predictable navigation | Pending |
| Keyboard, rotation, safe areas | Controls remain usable | Pending |
| Disable network and reconnect | Offline behavior and recovery work | Pending |
| Close and reopen | Session behavior is consistent | Pending |
| Check browser toolbar | Record Custom Tab fallback; expected until association verified | Pending |

Installation reference: download the ZIP from the successful Actions run, extract it, then install only zidavo-test-debug.apk on a trusted test device. Do not treat the debug signing key or test package ID as production credentials. If the APK is not offered for installation, record the exact device warning rather than disabling security protections indiscriminately. Record device model, Android version, date and observed failures before marking any test passed.


## Verified disposable bundle — 30 December 2026

- GitHub Actions run: https://github.com/mircea89stefanutz-commits/mircea89stefanutz-commits.github.io/actions/runs/52774033598 (success).
- Commit: `99eac911a12f0d163e1e00fb9360610af92e5ef5`.
- Debug APK and disposable debug-signed AAB uploaded as separate workflow artifacts.
- Bundle signing and verification steps passed; release preflight run `52774033706` also passed.
- AAB artifact: `zidavo-android-test-bundle-debug`, ID `18251080930`; archive digest `sha256:9a8a477b6c6a1bc1020133d575bec4734a6e894cfe04ffede68e0cf8e32220aa`.
- APK artifact: `zidavo-android-test-debug`, ID `18250718269`; archive digest `sha256:217ec175e2dc436444cf5c2d58d9096fe83a9e428b4dca32635140d151a3eccd`.
- These are test artifacts, not production-signed or authorized for Play submission. Physical device testing, production identity/signing, Digital Asset Links and Play Console remain release gates.
