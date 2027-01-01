-- Align production RLS policies with the already-verified staging policy set.
-- This migration removes duplicate permissive policies and evaluates auth.uid()
-- once per statement via scalar subqueries. It does not alter table grants,
-- function privileges, data, or SECURITY DEFINER RPCs.

begin;

-- Remove redundant SELECT policy on applications; "View applications" has
-- the same predicate and remains the canonical policy.
drop policy if exists "owners_receive_offers_buildconnect" on public.job_applications;

-- Keep one public-readable jobs policy.
drop policy if exists "Anyone can view jobs" on public.jobs;

-- Keep one authenticated UPDATE policy for notifications.
drop policy if exists "Users mark own notifications" on public.notifications;

-- Recreate authenticated ownership policies using initplan-friendly auth.uid().
drop policy if exists "Apply for jobs" on public.job_applications;
create policy "Apply for jobs"
on public.job_applications
for insert
to authenticated
with check (
  applicant_id = (select auth.uid())
  and exists (
    select 1
    from public.jobs
    where jobs.id = job_applications.job_id
      and jobs.user_id <> (select auth.uid())
  )
);

drop policy if exists "View applications" on public.job_applications;
create policy "View applications"
on public.job_applications
for select
to authenticated
using (
  applicant_id = (select auth.uid())
  or exists (
    select 1
    from public.jobs
    where jobs.id = job_applications.job_id
      and jobs.user_id = (select auth.uid())
  )
);

drop policy if exists "Users can post own jobs" on public.jobs;
create policy "Users can post own jobs"
on public.jobs
for insert
to authenticated
with check ((select auth.uid()) = user_id);

drop policy if exists "Users delete own jobs" on public.jobs;
create policy "Users delete own jobs"
on public.jobs
for delete
to authenticated
using ((select auth.uid()) = user_id);

drop policy if exists "Users update own jobs" on public.jobs;
create policy "Users update own jobs"
on public.jobs
for update
to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

drop policy if exists "Users read own notifications" on public.notifications;
create policy "Users read own notifications"
on public.notifications
for select
to authenticated
using (user_id = (select auth.uid()));

drop policy if exists "Users update own notifications" on public.notifications;
create policy "Users update own notifications"
on public.notifications
for update
to authenticated
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

drop policy if exists "Users can create own profile" on public.profiles;
create policy "Users can create own profile"
on public.profiles
for insert
to authenticated
with check ((select auth.uid()) = id);

drop policy if exists "Users can update own profile" on public.profiles;
create policy "Users can update own profile"
on public.profiles
for update
to authenticated
using ((select auth.uid()) = id)
with check ((select auth.uid()) = id);

drop policy if exists "Users can view own profile" on public.profiles;
create policy "Users can view own profile"
on public.profiles
for select
to authenticated
using ((select auth.uid()) = id);

commit;
