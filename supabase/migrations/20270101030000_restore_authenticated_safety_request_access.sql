-- Restore the browser application's least-privilege access to safety requests.
-- RLS remains the row-level boundary: authenticated users may insert requests
-- for themselves and read only their own requests. No UPDATE or DELETE is granted.
begin;
grant select, insert on table public.zidavo_safety_requests to authenticated;
commit;
