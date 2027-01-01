# ZIDAVO database migration ledger

## RLS alignment migration

Canonical SQL source:
`supabase/migrations/20270101010000_align_production_rls_with_staging.sql`

The migration was applied independently to both Supabase projects using the Supabase migration API. That API assigned a database-side version at execution time, so the recorded versions differ by environment:

| Environment | Project ref | Recorded version | Migration name |
|---|---|---:|---|
| Staging | `wmcneaxwgdglpiwyaqso` | `20270101094318` | `align_production_rls_with_staging` |
| Production | `ecjssjrjhhykhkshmbyf` | `20270101094354` | `align_production_rls_with_staging` |

This is an execution-history difference, not a SQL-content difference. Both environments were checked after application and have the same intended policies for `job_applications`, `jobs`, `notifications`, and `profiles`.

## Remote migration history snapshot (2027-01-01)

The two projects do not have identical migration histories. This is broader than the timestamp difference for the RLS alignment migration.

**Staging** currently records these migrations:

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

**Production** currently records these migrations:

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

This snapshot is a factual record of the remote migration tables, not a claim that every historical SQL file is present in the current repository. Do not assume that staging-only and production-only names are interchangeable or that the environments can be reconciled by copying timestamps.

## Validation recorded

- Staging and production RLS policy definitions were queried after application.
- The duplicate permissive policies were removed.
- The affected ownership policies use scalar subqueries around `auth.uid()`.
- A transaction-scoped RLS smoke query using a non-existent test subject returned zero visible profiles, applications, and notifications in both environments.
- Supabase security, performance, and health checks completed after the change.
- Current Supabase checks still report three authenticated-callable `SECURITY DEFINER` RPC warnings in both projects. These RPCs are intentional application entry points and must not be blindly revoked or converted to invoker mode.
- Production Auth still reports leaked-password protection disabled.
- Production reports `pg_net` installed in `public`.
- A read-only foreign-key/index audit in production found seven FK columns without a valid leading-column index: `job_applications.applicant_id`, `jobs.user_id`, `notifications.job_id`, `zidavo_conversations.client_id`, `zidavo_conversations.tradesperson_id`, `zidavo_messages.sender_id`, and `zidavo_safety_requests.user_id`. No indexes were added; index choices should be reviewed against query patterns and existing composite indexes first.

## Important limitations

The transaction-scoped smoke query verifies default-deny behaviour for a subject with no matching rows; it is not a substitute for authenticated end-to-end tests using two real test accounts (owner and tradesperson). Those tests must verify that each account can see and modify only its own permitted records, and that chat and offer RPCs enforce membership and ownership.

Do not blindly rename either database migration version or edit Supabase migration history to force the environments to share a timestamp. Before using `supabase db push` or another CLI-based migration workflow, reconcile the repository's migration history with both remote histories using the Supabase CLI migration repair workflow and a reviewed plan. Do not reset either project.

## Remaining database release gates

- Reconstruct and reconcile the complete migration history for both environments before adopting a CLI migration workflow.
- Review the three callable `SECURITY DEFINER` RPCs and preserve their intended authenticated use while validating ownership checks.
- Enable leaked-password protection in Supabase Auth settings.
- Review whether `pg_net` can be moved out of the `public` schema safely.
- Review the seven missing FK indexes against actual query plans and workload before adding any.
- Run authenticated two-account RLS and RPC tests before release.
