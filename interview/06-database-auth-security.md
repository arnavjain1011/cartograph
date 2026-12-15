# Database, identity and security

Clerk manages users, sessions and organizations. The app uses Clerk session tokens when creating user-scoped Supabase clients. Supabase's third-party auth must trust the Clerk instance. Postgres row-level policies use claims such as the organization ID to restrict rows. The workspace expects an `org_name` session claim. Authentication answers “who?”; authorization answers “may this identity access this organization's analysis?”

The checked-in `supabase/migrations/` defines organizations, projects, analyses, files, edges and related data, policies, functions, progress, roles, routes and AI cache. Study the actual SQL and generated `lib/supabase/database.types.ts`; there are nine migrations, including explicit server-role grants for newer Supabase projects. The service/admin client uses `SUPABASE_SECRET_KEY` and can perform privileged operations. Never expose it through `NEXT_PUBLIC_` or a client component, and never assume RLS will protect an unscoped admin request.

A public Supabase publishable key identifies the project and can be shipped to the browser; data protection relies on policies and grants. A secret key is server-only. A migration that applies correctly is not proof that every cross-tenant access is denied: test with separate test organizations and identities before production use.

Other considerations include GitHub archive extraction and size limits, auth checks on server actions, sanitized error reporting, prompt injection in source code, trace privacy, cache isolation and API quotas. These are areas for a review, not claims that a full audit was completed.
