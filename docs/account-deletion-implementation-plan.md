# ZIDAVO account deletion — implementation plan

Status: design only; not enabled in production.

## Verified database dependencies
- jobs.user_id -> auth.users, NO ACTION, nullable.
- profiles.id, job_applications.applicant_id, notifications.user_id, zidavo_safety_requests.user_id -> auth.users, CASCADE.
- conversations.client_id and tradesperson_id -> auth.users, CASCADE; conversations.job_id -> jobs, CASCADE.
- messages.sender_id -> auth.users, CASCADE; messages.conversation_id -> conversations, CASCADE.
- applications and notifications also cascade from jobs.

Deleting a user directly can destroy both participants' conversation history, or fail because of jobs. Do not deploy direct deletion yet.

## Proposed implementation
1. Define actual retention rules with operator and legal review. Do not retain all messages by default or claim that anonymisation alone removes personal data.
2. Create an isolated staging environment with disposable accounts. Never use real production accounts for deletion tests.
3. Design an inactive-account state and enforce it in all relevant RLS policies and privileged functions, including jobs, offers, chat and notifications. Prevent old JWTs from continuing access during deletion.
4. Implement server-only authenticated deletion workflow. Derive subject from verified JWT, never from caller-provided ID. Require explicit confirmation and recent authentication. Rate limit and make requests idempotent.
5. For content that must remain available to other users under a documented lawful purpose, design a separate pseudonymous reference or tombstone. Messages and job text may themselves contain personal data; apply retention and redaction rules rather than merely replacing sender IDs. Ensure closed conversations cannot accept new messages.
6. Remove or anonymise own public jobs according to documented rules; inspect downstream notifications and offers before doing so. Handle storage through supported Storage API if applicable.
7. Delete Auth user using server-only admin API, after dependent records are handled. Revoke sessions where supported, verify auth deletion, and verify the application rejects outstanding tokens on sensitive paths.
8. Record only minimal non-identifying operational result; handle failures without exposing data or claiming completion. Document backup and processor retention separately.
9. Test in staging: both roles, own and foreign account, public jobs, offers, conversations, unread notifications, repeated request, interrupted workflow, old token, storage ownership, and no cross-user data loss.
10. Only after successful staging and review: deploy to production and connect UI. Keep request-based flow until then.

## Sources
- https://supabase.com/docs/guides/auth/managing-user-data
- https://supabase.com/docs/guides/auth/sessions

## Launch gate
No automated account deletion in production until retention, data flows, authorization and tests are verified.
