# Next.js and project map

If you know Express: instead of registering every route with `app.get` or `app.post`, Next.js App Router uses files and folders. `app/(workspace)/page.tsx` defines a page; `(workspace)` groups files without adding that text to the URL. `app/(workspace)/analyses/[id]/page.tsx` handles a dynamic analysis path. `"use server"` action functions are callable server-side entry points; they still need authentication, validation and authorization.

A server component can fetch on the server; client components support state, events, effects and browser APIs. `proxy.ts` integrates Clerk protection. Client-safe variables start with `NEXT_PUBLIC_`; privileged Supabase and Gemini keys must remain on the server.

```text
app/             App Router pages, layouts and server actions
components/      forms, analysis view, dependency map and progress UI
lib/parser/      source walk, AST extraction, module resolution, adapters
lib/graph/       graph traversal, folding, grouping and insights
lib/pipeline/    GitHub download, stage execution and database writes
lib/analysis/    reconstruct stored analysis and build explanation context
lib/ai/          Gemini-compatible client, prompts, cache and explanation tasks
lib/supabase/    server, browser and admin clients; generated types
supabase/migrations/  SQL schema, policies and pipeline functions
scripts/         standalone parsing, graph counts and analysis commands
docs/            product and phase specifications
public/          static assets
```

Read `scripts/parse.ts` → `lib/parser/index.ts` → extraction/resolution → `lib/graph/` to understand deterministic analysis. Then follow `app/(workspace)/actions.ts` → pipeline → Supabase; finally follow analysis page → `components/analysis-view.tsx` → `lib/ai/tasks.ts`.
