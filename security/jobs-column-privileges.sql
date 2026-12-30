-- ZIDAVO candidate hardening; NOT applied to production.
-- Review and test in a staging clone before deployment.
-- Preserve table-level UPDATE for other columns, but restrict jobs explicitly.
BEGIN;
REVOKE UPDATE ON TABLE public.jobs FROM anon, authenticated;
REVOKE UPDATE (id, title, description, location, budget, created_at, user_id)
  ON TABLE public.jobs FROM anon, authenticated;
GRANT UPDATE (title, description, location, budget)
  ON TABLE public.jobs TO authenticated;
DO $$
BEGIN
  IF has_column_privilege('authenticated','public.jobs','id','UPDATE')
     OR has_column_privilege('authenticated','public.jobs','created_at','UPDATE')
     OR has_column_privilege('authenticated','public.jobs','user_id','UPDATE')
     OR NOT has_column_privilege('authenticated','public.jobs','title','UPDATE')
     OR NOT has_column_privilege('authenticated','public.jobs','description','UPDATE')
     OR NOT has_column_privilege('authenticated','public.jobs','location','UPDATE')
     OR NOT has_column_privilege('authenticated','public.jobs','budget','UPDATE')
     OR has_column_privilege('anon','public.jobs','title','UPDATE') THEN
    RAISE EXCEPTION 'Unexpected jobs update privileges';
  END IF;
END $$;
REVOKE INSERT ON TABLE public.jobs FROM anon, authenticated;
REVOKE INSERT (id, title, description, location, budget, created_at, user_id)
  ON TABLE public.jobs FROM anon, authenticated;
GRANT INSERT (title, description, location, budget, user_id)
  ON TABLE public.jobs TO authenticated;
DO $insert_check$
BEGIN
  IF has_column_privilege('authenticated','public.jobs','id','INSERT')
     OR has_column_privilege('authenticated','public.jobs','created_at','INSERT')
     OR NOT has_column_privilege('authenticated','public.jobs','user_id','INSERT')
     OR NOT has_column_privilege('authenticated','public.jobs','title','INSERT')
     OR has_column_privilege('anon','public.jobs','title','INSERT') THEN
    RAISE EXCEPTION 'Unexpected jobs insert privileges';
  END IF;
END $insert_check$;
COMMIT;
