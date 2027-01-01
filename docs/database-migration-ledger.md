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

## Validation recorded

- Staging and production RLS policy definitions were queried after application.
- The duplicate permissive policies were removed.
- The affected ownership policies use scalar subqueries around `auth.uid()`.
- A transaction-scoped RLS smoke query using a non-existent test subject returned zero visible profiles, applications, and notifications in both environments.
- Supabase security, performance, and health checks completed after the change.

## Important limitation

The transaction-scoped smoke query verifies default-deny behaviour for a subject with no matching rows; it is not a substitute for authenticated end-to-end tests using two real test accounts (owner and tradesperson). Those tests must verify that each account can see and modify only its own permitted records, and that chat and offer RPCs enforce membership and ownership.

Do not blindly rename either database migration version or edit Supabase migration history to force the environments to share a timestamp. Before using `supabase db push` or another CLI-based migration workflow, reconcile the repository's migration history with both remote histories using the Supabase CLI migration repair workflow and a reviewed plan. Do not reset either project.

## Remaining database release gates

- Review the three callable `SECURITY DEFINER` RPCs and preserve their intended authenticated use while validating ownership checks.
- Enable leaked-password protection in Supabase Auth settings.
- Review whether `pg_net` can be moved out of the `public` schema safely.
- Run authenticated two-account RLS and RPC tests before release.
