# ZIDAVO launch readiness and customer acquisition

Working branch: release/android-launch-prep
Scope: free UK homeowner and tradesperson marketplace. No subscriptions, payments or commissions in this launch plan.

## 1. Release gates

| Gate | Required evidence | Status |
| --- | --- | --- |
| Core web flows | Registration, job posting, application, acceptance, private chat, sign-out and recovery tested using authorised test accounts | Pending |
| Access isolation | Two distinct test accounts cannot read or modify each other's private data outside authorised relationships; owner-only offer decisions verified | Pending live retest |
| Browser security | Review dependency pinning, output encoding, authentication redirects, session handling and public endpoint permissions | In progress; static HTML injection sinks removed and referrer policy added in branch |
| Operational safety | Review backup/recovery ownership, incident contact and secret rotation procedure; no production data used in testing | Pending |
| Privacy and deletion | Final operator/contact, published policy and terms, tested deletion request and documented processing | Pending |
| Android | Production package ID, signing, Digital Asset Links, real device validation, store review | Pending |
| iPhone | Native-value approach, iOS build, real-device testing and App Review | Pending |
| Public deployment | Review and merge approved changes, verify live site and rollback plan | Pending |

Do not treat a debug build, emulator smoke test or static source inspection as proof of production security or store readiness. Do not test against other users or external systems without authorisation. No claim of hacker-proof security.

## 2. Launch sequence

1. Finish essential functionality and isolation tests.
2. Resolve privacy, support and account deletion operations.
3. Prepare Android and iPhone distribution in parallel; publish only after each channel meets its gates.
4. Verify public website and mobile listings after deployment.
5. Begin local acquisition once a working public onboarding route exists.

## 3. Customer acquisition pilot

Initial suggested geography: one manageable UK locality, then expand only after measuring engagement. The locality is not yet selected.

- Recruit both homeowners and relevant tradespeople, not only downloads.
- Invite local tradespeople directly with clear free-use messaging and no promises of guaranteed work.
- Reach homeowners through relevant local communities and partnerships, respecting group rules and privacy.
- Use a simple call to action: post a job or join as a tradesperson.
- Use fictional or authorised material for demos; do not expose private chat or customer data.
- Track signups by role, first jobs posted, applications per job, conversations started and successful connections only where users voluntarily report them.
- Review weekly: if homeowners post but tradespeople do not respond, recruit supply; if tradespeople join without jobs, focus on homeowner demand.

No fabricated testimonials, paid campaigns, scraping, unsolicited bulk messages or collection of unnecessary personal data. No pricing or premium promises at launch.

## 4. Definition of ready

The launch owner records the actual date, build/commit, tester, result and outstanding defects. Critical privacy, authorisation or account-access failures block release. Minor issues are triaged explicitly rather than silently ignored.
