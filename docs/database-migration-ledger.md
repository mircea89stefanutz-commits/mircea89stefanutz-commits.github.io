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

## Important limitations

Authenticated end-to-end tests using dedicated client and tradesperson test accounts remain outstanding. They must verify positive and negative access, ownership, account switching, chat membership, and offer RPC behaviour.

Do not blindly rename migration versions or edit Supabase migration history to force the environments to share timestamps. Before using `supabase db push` or another CLI-based migration workflow, reconcile the repository's migration history with both remote histories using the Supabase CLI migration repair workflow and a reviewed plan. Do not reset either project.

## Remaining database release gates

- Reconstruct and reconcile the complete migration history for both environments before adopting a CLI migration workflow.
- Review the three callable `SECURITY DEFINER` RPCs and preserve their intended authenticated use while validating ownership checks.
- Enable leaked-password protection in Supabase Auth settings.
- Review whether `pg_net` can be moved out of the `public` schema safely.
- Run authenticated two-account RLS and RPC tests before release.
