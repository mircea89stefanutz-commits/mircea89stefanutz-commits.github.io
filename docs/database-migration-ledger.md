# ZIDAVO database migration ledger

## RLS alignment migration

Canonical SQL source:
`supabase/migrations/20270101010000_align_production_rls_with_staging.sql`

The migration was applied independently to both Supabase projects using the Supabase migration API. That API assigned a database-side version at execution time, so the recorded versions differ by environment:

| Environment | Project ref | Recorded version | Migration name |
|---|---|---:|---|
| Staging | `wmcneaxwgdglpiwyaqso` | `20270101094318` | `align_production_rls_with_staging` |
| Production | `ecjssjrjhhykhkshmbyf` | `20270101094354` | `align_production_rls_with_staging` |

Both environments have matching intended RLS policies for `job_applications`, `jobs`, `notifications`, and `profiles`.

## Foreign-key index alignment

Canonical SQL source:
`supabase/migrations/20270101020000_align_foreign_key_indexes.sql`

This migration was applied successfully to staging and production. It uses `CREATE INDEX IF NOT EXISTS` for seven indexes. Staging already had the indexes, so the migration was a no-op there; production received the missing indexes.

| Environment | Project ref | Recorded version | Migration name |
|---|---|---:|---|
| Staging | `wmcneaxwgdglpiwyaqso` | `20270101094659` | `align_foreign_key_indexes` |
| Production | `ecjssjrjhhykhkshmbyf` | `20270101094659` | `align_foreign_key_indexes` |

A post-migration catalog query confirmed that every public foreign key in both projects now has a valid, ready index whose leading column(s) cover the FK columns.

## Remote migration history snapshot (2027-01-01)

The two projects do not have identical migration histories. This is broader than the timestamp difference for the RLS alignment migration.

**Staging** records:

| Recorded version | Name |
|---|---|
| `20261231223627` | `zidavo_staging_core_schema` |
| `20261231223706` | `zidavo_staging_core_functions_and_triggers` |
| `20261231223744` | `zidavo_staging_safety_validation_alignment` |
| `20261231224641` | `zidavo_staging_rls_and_fk_performance` |
| `20270101003126` | `restrict_anon_access_to_private_tables` |
| `20270101003133` | `limit_anonymous_jobs_access_to_read_only` |
| `20270101003203` | `least_privilege_authenticated_table_access` |
| `20270101094318` | `align_production_rls_with_staging` |
| `20270101094659` | `align_foreign_key_indexes` |

**Production** records:

| Recorded version | Name |
|---|---|
| `20261229091600` | `zidavo_private_chat` |
| `20261229201637` | `zidavo_chat_read_receipts` |
| `20261229202129` | `zidavo_mark_messages_read` |
| `20261229225026` | `zidavo_restrict_internal_function_execution` |
| `20261229225120` | `zidavo_revoke_unneeded_table_privileges` |
| `20261229225219` | `zidavo_hide_budget_from_anonymous_job_reads` |
| `20261229225315` | `zidavo_hide_budget_from_authenticated_job_reads` |
| `20261229231435` | `zidavo_offer_response_pending_only` |
| `20261229235053` | `zidavo_pin_offer_trigger_search_path` |
| `20261230001531` | `zidavo_remove_direct_offer_status_update` |
| `20261230082651` | `zidavo_private_safety_requests` |
| `20261230083640` | `zidavo_safety_requests_private_submission` |
| `20261230083650` | `zidavo_remove_permissive_safety_policy` |
| `20261230103735` | `zidavo_safety_request_status_tracking` |
| `20270101094354` | `align_production_rls_with_staging` |
| `20270101094659` | `align_foreign_key_indexes` |

This snapshot is a factual record of the remote migration tables, not a claim that every historical SQL file is present in the current repository. Do not assume that staging-only and production-only names are interchangeable or that the environments can be reconciled by copying timestamps.

## Validation recorded

- Staging and production RLS policy definitions were queried after application.
- Duplicate permissive policies were removed; affected ownership policies use scalar subqueries around `auth.uid()`.
- A transaction-scoped RLS smoke query using a non-existent test subject returned zero visible profiles, applications, and notifications in both environments. This verifies default-deny for that subject only, not positive access for valid users.
- The foreign-key index audit was repeated after the index migration; all public FKs in both environments now have valid, ready leading-column index coverage.
- Supabase security, performance, and health checks completed after the changes.
- Both projects still report three authenticated-callable `SECURITY DEFINER` RPC warnings. These are intentional application entry points and must not be blindly revoked or converted to invoker mode.
- Production Auth still reports leaked-password protection disabled.
- Production reports `pg_net` installed in `public`.

## Follow-up security audit (2027-01-01)

- Rechecked the three authenticated RPCs: `respond_to_offer`, `zidavo_mark_messages_read`, and `zidavo_start_chat`. Each is owned by `postgres`, is `SECURITY DEFINER`, pins `search_path` to the empty string, and is executable by `authenticated`. Their existing caller/ownership checks remain essential; do not revoke access or change execution mode without replacing the application contract and testing it.
- The notification trigger actually attached to `job_applications` is `buildconnect_offer_notification_trigger`, calling `buildconnect_offer_notification()`. The similarly named legacy functions `notify_applicant`, `notify_job_owner`, and `notify_new_offer` have no user triggers attached in either environment. They were not changed or dropped.
- The three authenticated RPCs are distinct from the notification trigger functions. The Supabase linter warnings are about the intended authenticated RPCs, not the trigger-only notification function.
- The application-owned routine scan found no calls to `net.http_get`, `net.http_post`, `net.http_delete`, or other `pg_net` APIs. The extension's own grant-management routines and `net` functions account for the inspected references.
- The `public` and `net` schemas deny `CREATE` to `anon`, `authenticated`, and `PUBLIC` in production.
- The extension catalog reports 28 extension-owned catalog dependencies for `pg_net`. This is not evidence that moving the extension is safe; do not run `ALTER EXTENSION ... SET SCHEMA` without a supported Supabase migration path and a dependency/operational review.
- The production linter still reports seven FK indexes as unused immediately after creation. This is expected on very small/quiet tables and is not a reason to remove indexes that provide FK leading-column coverage.

### RPC execution-grant comparison (2027-01-01)

A direct catalog comparison of the three application RPCs found an environment-specific ACL difference:

| RPC | Staging execute roles | Production execute roles |
|---|---|---|
| `respond_to_offer` | `authenticated, postgres, service_role` | `authenticated, postgres` |
| `zidavo_mark_messages_read` | `authenticated, postgres, service_role` | `authenticated, postgres` |
| `zidavo_start_chat` | `authenticated, postgres, service_role` | `authenticated, postgres` |

The browser application invokes these RPCs through the signed-in Supabase client, so its observed call path uses the `authenticated` grant in both environments. The extra `service_role` grants in staging are not needed by the inspected browser call sites. They were not changed: confirm whether any trusted backend integration depends on them before attempting to align or revoke grants. The three functions retain their caller/participant checks and empty `search_path` in both environments.

## Important limitations

Authenticated end-to-end tests using dedicated client and tradesperson test accounts remain outstanding. They must verify positive and negative access, ownership, account switching, chat membership, and offer RPC behaviour.

Do not blindly rename migration versions or edit Supabase migration history to force the environments to share timestamps. Before using `supabase db push` or another CLI-based migration workflow, reconcile the repository's migration history with both remote histories using the Supabase CLI migration repair workflow and a reviewed plan. Do not reset either project.

## Remaining database release gates

- Reconstruct and reconcile the complete migration history for both environments before adopting a CLI migration workflow.
- Review the three callable `SECURITY DEFINER` RPCs and preserve their intended authenticated use while validating ownership checks.
- Enable leaked-password protection in Supabase Auth settings. In the Supabase Dashboard, open **Authentication → Providers → Email** (direct route: `/dashboard/project/<project-ref>/auth/providers?provider=Email`) and enable the leaked-password protection option under password security. Supabase documents this feature as available on the Pro plan and above. Verify the setting separately for staging and production; it is not a SQL migration and cannot be confirmed from database catalog queries.
- Leave `pg_net` in place until its extension schema can be moved through a supported, dependency-reviewed process.
- Run authenticated two-account RLS and RPC tests before release.

## Authenticated safety-request access restoration (2027-01-01)

A post-audit comparison found that production had the two RLS policies for safety-request submission and own-request reads, but lacked the corresponding table-level `INSERT` and `SELECT` grants to `authenticated`. The browser application directly inserts into and selects from `public.zidavo_safety_requests`, so this ACL mismatch could make the safety/privacy request form fail in production even though staging worked.

Canonical SQL source:
`supabase/migrations/20270101030000_restore_authenticated_safety_request_access.sql`

The migration grants only `SELECT` and `INSERT` to `authenticated`. Existing RLS policies continue to restrict inserts to rows owned by `auth.uid()`, with an allowed request kind and 10–2000 trimmed characters, and reads to the caller's own rows. No `UPDATE` or `DELETE` grant was added, and service-role privileges were not changed.

| Environment | Project ref | Recorded version | Migration name |
|---|---|---:|---|
| Staging | `wmcneaxwgdglpiwyaqso` | `20270101103114` | `restore_authenticated_safety_request_access` |
| Production | `ecjssjrjhhykhkshmbyf` | `20270101103115` | `restore_authenticated_safety_request_access` |

Post-migration privilege checks in both projects confirmed `authenticated` has `SELECT=true`, `INSERT=true`, `UPDATE=false`, and `DELETE=false` on the table. This confirms table-level permissions, not a full authenticated browser submission/read test; the dedicated staging E2E checks remain required.
