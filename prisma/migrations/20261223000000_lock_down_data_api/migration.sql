-- Supabase exposes the "public" schema through its auto-generated Data API (PostgREST/GraphQL)
-- to the anon and authenticated roles. Borrowly never uses that API: all access goes through
-- Prisma as the table owner, which bypasses RLS. So deny the API roles entirely.

-- 1. Row Level Security on every table, with no policies = default deny.
--    Includes Prisma's own _prisma_migrations table.
DO $$
DECLARE t record;
BEGIN
  FOR t IN SELECT tablename FROM pg_tables WHERE schemaname = 'public' LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', t.tablename);
  END LOOP;
END $$;

-- 2. Remove the API roles' privileges now and for tables created by later migrations.
--    The roles exist only on Supabase, so this is skipped on a plain PostgreSQL server.
DO $$
DECLARE r text;
BEGIN
  FOREACH r IN ARRAY ARRAY['anon', 'authenticated'] LOOP
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = r) THEN
      EXECUTE format('REVOKE ALL ON ALL TABLES IN SCHEMA public FROM %I', r);
      EXECUTE format('REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM %I', r);
      EXECUTE format('ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON TABLES FROM %I', r);
      EXECUTE format('ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON SEQUENCES FROM %I', r);
    END IF;
  END LOOP;
END $$;
