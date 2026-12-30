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


## Android launch gate — working checklist (2026-12-30)

Work on branch `release/android-launch-prep`; do not deploy or merge to main until reviewed.

### Verified repository inputs
- Manifest has ZIDAVO name, standalone display, root-relative scope and start URL, PNG 192/512 and maskable 512 icons.
- The current repository contains no Android project, signing configuration or store package in the inspected root.
- The legal draft explicitly has unresolved operator/contact, retention and deletion details. Do not publish it as final.

### Build and validation order
1. Check live PWA with Lighthouse and actual Android Chrome. Record results separately; repository checks do not replace device tests.
2. Select an owned, unique Android package ID and document it. Do not reuse or invent a certificate fingerprint.
3. Pin and record Bubblewrap/JDK/Android SDK versions; generate the Android project in an isolated branch. Build a debug-only test package first, without release credentials.
4. Test authentication redirects, back navigation, external links, keyboard, offline behavior, and app lifecycle on real Android devices.
5. Create and retain release signing credentials securely outside source control, only when release setup is approved. Use the actual Play App Signing certificate fingerprint where applicable.
6. Add and deploy Digital Asset Links only after verifying package ID and fingerprint. Re-test origin verification and fullscreen behavior.
7. Build and inspect a signed AAB, then upload to Play Console test track. Do not claim release readiness until the artifact is inspected and tested.
8. Complete store listing, support contact, public privacy policy, data safety declarations, and account deletion requirements. Verify the actual deletion flow end to end before making claims.
9. Confirm developer account type, testing requirements, and store review status in Play Console. Record evidence and dates; no fixed public launch date until requirements and approval are confirmed.

### Store listing draft (not submitted)
- App name: ZIDAVO
- Short description draft: Find local tradespeople and post home improvement jobs. No platform commission.
- Long description draft: Connect with local tradespeople and homeowners. Post jobs, receive offers and discuss details directly in private conversations. ZIDAVO does not charge a platform commission. Users are responsible for agreeing work and payment directly.
- Screenshots: capture from actual test builds with fictional data only; verify all claims against implemented features.

### Explicitly not done
No package ID selected, native package generated, signing key created, Digital Asset Links published, privacy policy approved, store account created, payment made, or store submission initiated by this checklist.
