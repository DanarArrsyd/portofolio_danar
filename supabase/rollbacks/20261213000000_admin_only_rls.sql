-- Reverts 20261213000000_admin_only_rls.sql.
-- WARNING: every signed-in user becomes an admin again. Only run this while
-- public signup is disabled.

BEGIN;
SET LOCAL lock_timeout = '5s';

ALTER POLICY "Auth insert profile" ON public.profile TO public
  USING (auth.role() = 'authenticated') WITH CHECK (auth.role() = 'authenticated');
ALTER POLICY "Auth insert education" ON public.education TO public
  USING (auth.role() = 'authenticated') WITH CHECK (auth.role() = 'authenticated');
ALTER POLICY "Auth insert skills" ON public.skills TO public
  USING (auth.role() = 'authenticated') WITH CHECK (auth.role() = 'authenticated');
ALTER POLICY "Auth insert experience" ON public.experience TO public
  USING (auth.role() = 'authenticated') WITH CHECK (auth.role() = 'authenticated');
ALTER POLICY "Auth insert events" ON public.events TO public
  USING (auth.role() = 'authenticated') WITH CHECK (auth.role() = 'authenticated');
ALTER POLICY "Auth insert certifications" ON public.certifications TO public
  USING (auth.role() = 'authenticated') WITH CHECK (auth.role() = 'authenticated');
ALTER POLICY "Auth all portfolio" ON public.portfolio TO public
  USING (auth.role() = 'authenticated') WITH CHECK (auth.role() = 'authenticated');
ALTER POLICY "Auth read messages" ON public.messages TO public
  USING (auth.role() = 'authenticated');
ALTER POLICY "Auth delete messages" ON public.messages TO public
  USING (auth.role() = 'authenticated');
ALTER POLICY "Auth update messages" ON public.messages TO authenticated
  USING (true) WITH CHECK (true);
ALTER POLICY "Auth read page_visits" ON public.page_visits TO authenticated
  USING (true);
ALTER POLICY "Auth upload images" ON storage.objects TO public
  WITH CHECK (bucket_id = 'portfolio-images' AND auth.role() = 'authenticated');
ALTER POLICY "Auth delete images" ON storage.objects TO public
  USING (bucket_id = 'portfolio-images' AND auth.role() = 'authenticated');

DROP FUNCTION private.is_admin();
DROP TABLE private.admins;
REVOKE USAGE ON SCHEMA private FROM authenticated;

COMMIT;
