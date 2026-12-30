# ZIDAVO mobile release preparation

Status: preparation only. No store package has been built, signed or submitted.

## Existing web application
- Origin: https://mircea89stefanutz-commits.github.io/
- Manifest: https://mircea89stefanutz-commits.github.io/manifest.webmanifest
- Scope and start URL: relative to origin root.
- Mobile icons and standalone display configured in manifest.

## Android: Trusted Web Activity
Proposed route: Bubblewrap. Official references:
- https://developer.chrome.com/docs/android/trusted-web-activity/quick-start
- https://web.dev/codelabs/pwa-in-play

Steps:
1. Verify live manifest, HTTPS, service worker and mobile icons.
2. Choose an Android application ID after checking availability/ownership.
3. Initialize Bubblewrap using the live manifest.
4. Configure Android SDK, JDK and release signing outside version control.
5. Obtain the SHA-256 fingerprint of the actual app signing certificate. If Play App Signing is used, verify which fingerprint applies to distributed builds.
6. Publish Digital Asset Links at the origin root: https://mircea89stefanutz-commits.github.io/.well-known/assetlinks.json. Do not fabricate fingerprints.
7. Build Android App Bundle (AAB), test on real Android devices, verify full-screen origin validation and authentication.
8. Complete Play Console listing, privacy policy, data safety and account deletion requirements before submission.

Never commit signing keys, passwords or credentials. Do not use production user data for tests.

## iOS
A simple web wrapper is not assumed to satisfy App Review guideline 4.2.
Reference: https://developer.apple.com/app-store/review/guidelines/
Before choosing a wrapper, define and implement genuinely useful mobile functionality for homeowners and tradespeople. Candidates to evaluate, not promises: reliable notification delivery, useful native navigation, accessibility, and mobile-specific account management. Review privacy implications before adding device permissions. Test on actual iPhone/iPad and verify authentication, account deletion initiation, reporting and reviewer access.
No Apple project or IPA exists yet.

## Release gates
- Published privacy policy and terms with verified operator/contact information.
- Account deletion processing procedure and public support/deletion information as required.
- Verified notification delivery if advertised.
- Functional test of registration, job posting, offers, chat, sign-out and recovery.
- Store screenshots from real app builds using fictional or authorised data.
- No release claim until signed packages and store review status are verified.
