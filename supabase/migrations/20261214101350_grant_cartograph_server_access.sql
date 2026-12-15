-- New Supabase projects do not automatically grant Data API table access.
-- Grant the server-side service role only the operations used by this app.
-- Browser users retain their existing authenticated SELECT grants and RLS;
-- anonymous users receive no additional privileges.
grant select, insert on public.organizations, public.projects to service_role;
grant select, insert, update on public.analyses to service_role;
grant select, insert, delete on public.files to service_role;
grant insert on public.edges, public.routes to service_role;
grant select, insert on public.file_roles, public.ai_cache to service_role;
