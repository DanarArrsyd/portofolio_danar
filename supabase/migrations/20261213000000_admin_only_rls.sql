-- Restrict admin access to accounts listed in private.admins.
--
-- Before this, every policy accepted any signed-in user, so an open signup
-- form was enough to gain full write access and read the contact inbox.
--
-- Safe to run more than once. Runs as one transaction: if any policy is
-- missing or the admin account does not exist, nothing changes.
-- Rollback: supabase/rollbacks/20261213000000_admin_only_rls.sql

BEGIN;
SET LOCAL lock_timeout = '5s';

-- "private" is not an exposed API schema, so the list cannot be reached
-- through the REST API. RLS without policies is a second barrier.
CREATE SCHEMA IF NOT EXISTS private;
REVOKE ALL ON SCHEMA private FROM PUBLIC;
GRANT USAGE ON SCHEMA private TO authenticated;

CREATE TABLE IF NOT EXISTS private.admins (
  user_id    UUID PRIMARY KEY REFERENCES auth.users (id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
ALTER TABLE private.admins ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON private.admins FROM PUBLIC, anon, authenticated;

-- The site owner's account. Fails if this user does not exist.
INSERT INTO private.admins (user_id)
VALUES ('79a6208d-0149-4619-b496-14736dd3ae3b')
ON CONFLICT DO NOTHING;

-- SECURITY DEFINER lets policies consult the list without granting access to it.
CREATE OR REPLACE FUNCTION private.is_admin()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1 FROM private.admins WHERE user_id = (SELECT auth.uid())
  );
$$;
REVOKE ALL ON FUNCTION private.is_admin() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION private.is_admin() TO authenticated;

ALTER POLICY "Auth insert profile" ON public.profile TO authenticated
  USING ((SELECT private.is_admin())) WITH CHECK ((SELECT private.is_admin()));
ALTER POLICY "Auth insert education" ON public.education TO authenticated
  USING ((SELECT private.is_admin())) WITH CHECK ((SELECT private.is_admin()));
ALTER POLICY "Auth insert skills" ON public.skills TO authenticated
  USING ((SELECT private.is_admin())) WITH CHECK ((SELECT private.is_admin()));
ALTER POLICY "Auth insert experience" ON public.experience TO authenticated
  USING ((SELECT private.is_admin())) WITH CHECK ((SELECT private.is_admin()));
ALTER POLICY "Auth insert events" ON public.events TO authenticated
  USING ((SELECT private.is_admin())) WITH CHECK ((SELECT private.is_admin()));
ALTER POLICY "Auth insert certifications" ON public.certifications TO authenticated
  USING ((SELECT private.is_admin())) WITH CHECK ((SELECT private.is_admin()));
ALTER POLICY "Auth all portfolio" ON public.portfolio TO authenticated
  USING ((SELECT private.is_admin())) WITH CHECK ((SELECT private.is_admin()));
ALTER POLICY "Auth read messages" ON public.messages TO authenticated
  USING ((SELECT private.is_admin()));
ALTER POLICY "Auth delete messages" ON public.messages TO authenticated
  USING ((SELECT private.is_admin()));
ALTER POLICY "Auth update messages" ON public.messages TO authenticated
  USING ((SELECT private.is_admin())) WITH CHECK ((SELECT private.is_admin()));
ALTER POLICY "Auth read page_visits" ON public.page_visits TO authenticated
  USING ((SELECT private.is_admin()));
ALTER POLICY "Auth upload images" ON storage.objects TO authenticated
  WITH CHECK (bucket_id = 'portfolio-images' AND (SELECT private.is_admin()));
ALTER POLICY "Auth delete images" ON storage.objects TO authenticated
  USING (bucket_id = 'portfolio-images' AND (SELECT private.is_admin()));

COMMIT;
