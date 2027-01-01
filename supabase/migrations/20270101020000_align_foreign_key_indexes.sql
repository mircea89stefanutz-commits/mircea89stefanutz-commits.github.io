-- Bring production foreign-key supporting indexes into line with staging.
-- Each index is already present in staging; IF NOT EXISTS makes this migration
-- a no-op there and safely creates only the missing indexes in production.
-- Tables are currently small; review index usage again as traffic grows.

begin;

create index if not exists job_applications_applicant_id_idx
  on public.job_applications (applicant_id);

create index if not exists jobs_user_id_idx
  on public.jobs (user_id);

create index if not exists notifications_job_id_idx
  on public.notifications (job_id);

create index if not exists zidavo_conversations_client_id_idx
  on public.zidavo_conversations (client_id);

create index if not exists zidavo_conversations_tradesperson_id_idx
  on public.zidavo_conversations (tradesperson_id);

create index if not exists zidavo_messages_sender_id_idx
  on public.zidavo_messages (sender_id);

create index if not exists zidavo_safety_requests_user_id_idx
  on public.zidavo_safety_requests (user_id);

commit;
