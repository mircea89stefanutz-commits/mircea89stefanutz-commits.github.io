# ZIDAVO authenticated release smoke test

Run this checklist against staging before approving the launch PR. Use two dedicated test accounts and test data only. Before entering any test data, verify the app is actually connected to the staging Supabase project (`wmcneaxwgdglpiwyaqso`), not Production (`ecjssjrjhhykhkshmbyf`). The repository configuration has a Production fallback; a staging test requires an explicit staging configuration to be injected by the staging host. If you cannot verify the active project, stop and do not submit test data.

- **Client A** creates a job.
- **Tradesperson B** applies to that job.
- Keep a separate unrelated account available to verify isolation.

Do not use real customer accounts or production customer data for this test.

## Authentication and account isolation

- [ ] Register or sign in as Client A; confirm the session and profile load.
- [ ] Sign out, then sign in as Tradesperson B; confirm Client A's profile, notifications, applications and chat state are not displayed.
- [ ] Sign out and sign in as an unrelated account; confirm neither A nor B private records are exposed.
- [ ] Refresh the page while signed in and confirm the correct account is restored.
- [ ] Switch accounts without a full browser restart; confirm old badges, lists, chat threads and pending UI state are cleared.

## Jobs and applications

- [ ] Client A creates a job and can see it in their own jobs list.
- [ ] Tradesperson B can see the public job and submit one application.
- [ ] Tradesperson B can see their own application.
- [ ] Client A can see the application to their job.
- [ ] A third account cannot see either user's private application records.
- [ ] Tradesperson B cannot apply to their own job.
- [ ] Duplicate submission is prevented while a request is in progress.
- [ ] Client A can accept or reject a pending offer once; a second response is rejected.
- [ ] Tradesperson B cannot accept or reject their own application.

## Chat

- [ ] Client A can start a chat only with an applicant for Client A's job.
- [ ] Tradesperson B can open the matching conversation.
- [ ] Both participants can send and read messages.
- [ ] A third account cannot read the conversation or messages, nor send messages into it.
- [ ] A non-participant cannot mark another user's messages as read.
- [ ] Switch accounts while chat is open; confirm the previous conversation is cleared.
- [ ] Simulate a slow refresh/send response and confirm stale results do not overwrite the current account or conversation.

## Safety and privacy requests

- [ ] Submit a valid report and confirm it appears only in the submitter's own request history.
- [ ] Submit a privacy request and confirm it appears only in the submitter's own history.
- [ ] Confirm short or overlong details are rejected.
- [ ] Confirm account deletion requires the explicit checkbox and the UI does not imply immediate deletion.
- [ ] Confirm another account cannot read the request history.
- [ ] As Client A, enter an unsaved safety-request draft, then switch to Tradesperson B without restarting the browser; confirm the draft text, request type, deletion checkbox and old validation message are cleared.
- [ ] Switch back to Client A and confirm no draft from Tradesperson B is present.

## Mobile and release checks

- [ ] Repeat sign-in, job application and chat checks on a mobile viewport/device.
- [ ] Verify navigation, keyboard behaviour, form validation and loading/error states.
- [ ] Verify offline fallback and recovery after connectivity returns.
- [ ] Confirm no console errors or failed critical network requests.
- [ ] Record browser/device, build commit, tester, date and pass/fail notes.

## Supabase dashboard security checks

These settings are not database migrations. Verify each Supabase project separately in the Dashboard:

- [ ] Staging: verify leaked-password protection is enabled under Authentication → Providers → Email, if supported by the project's plan.
- [ ] Production: verify whether the current Supabase plan supports leaked-password protection. The current Production project returned a Dashboard error stating that HaveIBeenPwned.org leaked-password protection is available on Pro plans and above. Do not mark this control as enabled unless Supabase confirms it was saved.
- [ ] If the current plan does not support this control, record it as an outstanding security limitation. The release owner must explicitly decide whether to upgrade the plan or accept the documented residual risk before launch; do not silently waive the check.
- [ ] Confirm the configured minimum password length and character requirements meet the launch policy. Supabase recommends a minimum of 8 characters; confirm the chosen policy rather than assuming the default is sufficient.
- [ ] Re-run the Supabase security advisor for both projects and record the result.
- [ ] Review the three authenticated-callable SECURITY DEFINER RPC warnings against their authorization checks and authenticated application call paths. Do not revoke EXECUTE or change them to SECURITY INVOKER without regression tests.
- [ ] Review the Production pg_net-in-public warning separately; do not move the extension without checking its dependencies.

Reference: [Supabase password security](https://supabase.com/docs/guides/auth/password-security).

## Exit criteria

Do not merge or deploy if any isolation, ownership, offer, chat, or account-switch test fails. Record the exact failing step and fix it before repeating the full relevant section. Static GitHub Actions checks are not a substitute for this authenticated test. Any unsupported security control must be documented and explicitly accepted by the release owner; it must never be reported as enabled.
