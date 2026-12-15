# Cartograph: project deep dive

This is a code-reading guide for a developer who knows Express and MongoDB. It distinguishes what the inspected checkout contains from what remains to be verified. This is a tutorial-based project. As of the initial setup, package installation, lint and a local parser run succeeded; Clerk/Supabase startup and end-to-end behavior still depend on service setup.

## 1. The problem

As applications grow, developers need to understand relationships between files before changing code. Cartograph takes a public JavaScript/TypeScript repository and tries to display a navigable dependency map. A developer can explore modules, their imports and dependents, and request model-generated explanations using source context. The practical question is “where should I look and what might this change affect?” A map supports investigation; it cannot prove a change is safe or find every runtime dependency.

## 2. System boundaries

- Browser: interactive React UI and React Flow graph.
- Next.js: pages, server actions, user flow and trusted service calls.
- Clerk: user identity, sessions and organizations.
- Supabase: PostgreSQL tables, row-level policies, privileged writes and realtime progress.
- GitHub: unauthenticated fetches of public repo commits, archives and source at a SHA.
- Parser and graph library: AST-based extraction, import resolution, framework conventions and graph calculations.
- Gemini: file/folder explanations and classification on demand.
- LangSmith: optional traces for supported AI operations.

These are independent failure and security boundaries. The user's browser key for Supabase is not the same as a privileged server key. A server action must authenticate and authorize before using privileged access.

```mermaid
flowchart LR
  U[User] --> UI[Next.js / React]
  UI --> C[Clerk identity]
  UI --> S[Server actions]
  S --> G[GitHub public repo at pinned SHA]
  S --> P[Parser and graph logic]
  S --> D[Supabase Postgres and RLS]
  UI <--> D
  S --> O[Gemini]
  O -. optional tracing .-> L[LangSmith]
```

## 3. User journey

A user registers with Clerk, has an active organization, submits a public GitHub repository, watches an analysis run and opens its dependency map. They can select graph objects and request explanations. The app code creates or activates an organization during onboarding and expects an organization name claim. The exact end-to-end journey needs to be verified with real development credentials; the startup page alone is not sufficient evidence.

## 4. Next.js for an Express developer

Next's App Router derives pages from files. `(workspace)` is a route group and `[id]` is a dynamic segment. A server component can query and render on the server; client components provide interaction and browser APIs. `"use server"` marks server action code, which is still a backend entry point requiring input checks, identity and resource authorization. `proxy.ts` applies Clerk request protection.

`app/layout.tsx` provides global structure and Clerk integration. `app/(workspace)/page.tsx` loads workspace state; `app/(workspace)/analyses/[id]/page.tsx` loads a particular analysis. `components/analysis-view.tsx` coordinates the map and explanation UI. `app/start/` handles onboarding and organization activation.

## 5. Configuration and credentials

`lib/env.ts` asserts four Clerk path/redirect settings, two Clerk keys, a Supabase URL and two Supabase keys at server startup. `.env.example` provides the paths but leaves the keys blank. `GOOGLE_AI_API_KEY` is checked on the first AI call rather than startup. LangSmith is optional and disabled if not enabled with a key.

`AGENT_URL` appears in `.env.example` with a comment about `deep-agent/`, but that directory and a source reference to the variable were not found. The README's chat claim therefore needs independent confirmation and likely missing source; do not claim chat works based only on documentation.

Next.js loads `.env.local`, which is ignored by this checkout. Place secrets directly there; never commit them. Supabase's publishable key can be used in a browser but its secret key belongs on the server. Clerk's publishable key is public; its secret key is not. API access can incur costs, and model availability depends on account permissions.

## 6. Ingestion: URL to analysis

`lib/pipeline/github.ts` accepts GitHub URL forms or `owner/name`, validates names and normalizes them. It resolves GitHub HEAD to a 40-character commit SHA and downloads the public archive at that SHA. It enforces a 100 MB archive size cap and timeouts. GitHub's unauthenticated rate limit can affect usage. Public repositories are the supported path in the inspected fetch code.

`lib/pipeline/submit.ts` records organization/project/analysis rows and uses database uniqueness behavior to reduce duplicate submissions. `app/(workspace)/actions.ts` checks identity and organization context, then starts or resumes processing through the pipeline. `lib/pipeline/run.ts`, `stages.ts` and `store.ts` coordinate stages and writes. Read those files for actual failure and restart behavior; do not call this a separate durable job queue unless it is implemented and verified.

A useful failure analysis: a download can fail after a row exists, an analysis can be interrupted between stages, or an upstream service can be rate-limited. State transitions and error reporting should make those cases visible. A commit SHA ensures the archive refers to one source revision; it does not guarantee every import can be resolved.

## 7. Parsing

`lib/parser/` walks a project, identifies candidate files, extracts import/export constructs and resolves supported module references. Framework adapters infer some structural roles and routes from conventions. `ts-morph` provides access to TypeScript syntax structures; the graph is a representation of what the parser successfully found.

A local check using `node scripts/parse.ts .` found 81 files, parsed 80, skipped one declaration file, and produced 187 deduplicated edges in that specific checkout. It reported zero unresolved imports in that run. Those numbers are an observation for one input and version, not a performance benchmark or guarantee for other repositories.

Important limitations: external packages, excluded directories, dynamic code, runtime imports and unsupported resolution can limit the graph. The parser exposes coverage and unresolved reasons; interviewers may ask why “zero unresolved” does not prove complete runtime behavior.

## 8. Graph and canvas

`lib/graph/` holds computations for reachability, grouping/folding, views, details and insights. `components/map/` and React Flow render and navigate that data; dagre supplies layout support. Folding files into directory groups helps with visual clutter. Edge direction matters: inspect its source and target before describing “depends on” or “depended on by.” Reachability indicates paths through known edges, not guaranteed breakage.

A good experiment: run the parser on a small test repository, draw the expected graph, compare the parser output and inspect excluded and unresolved cases. Then introduce a supported import and see how the graph changes. Use a temporary test repository rather than someone's private code.

## 9. Data and tenant isolation

The nine SQL migrations under `supabase/migrations/` define tables, constraints, functions, organization-based RLS, progress and AI cache. Read the SQL for exact grants and policy predicates. The user-scoped Supabase client obtains a Clerk token; Supabase must be configured to accept that issuer. Policies compare an organization ID from claims with row organization IDs.

The privileged admin client uses `SUPABASE_SECRET_KEY` and can bypass ordinary row policies. Therefore the server must derive organization and authorization from trusted identity and scope the writes correctly. RLS is defense in depth, not proof that every application path is safe. Verify cross-tenant cases with separate test organizations after setup.

The app expects an `org_name` custom session claim; the Supabase/Clerk integration also needs the correct role claim. A standalone Postgres URL like the one used for Ghost AI is not a drop-in substitute for the Supabase Data API, realtime and RLS integration used here.

## 10. AI explanation and classification

`lib/ai/client.ts` configures a Gemini model for explanation and classification and creates the compatible client on demand. The model alias can change upstream. `lib/ai/tasks.ts` defines three tasks: file explanation, folder explanation and file classification. For file explanations, the app retrieves the relevant source at the analyzed SHA and verifies its SHA-256 hash against stored analysis data. It constructs context from the actual stored graph, applies a source size cap and requests text.

The classification call asks for a structured role from a fixed set; model-derived roles are distinguished from convention-derived structural roles. Structured output constrains shape and allowed labels, but not truth. Model-generated prose remains probabilistic and can be influenced by malicious content in a repository.

### Cache and tracing

The cache key includes task, model, prompt version and input. On a hit, the app can avoid model generation; changing inputs or model/prompt version can invalidate the cached answer. Correct isolation, complete inputs and handling of failures are still necessary. LangSmith tracing is wrapped around the AI calls when configured; trace retention and possible source-code exposure matter.

### Missing agent chat

The README describes agentic repository chat and `.env.example` describes an agent service, but the inspected checkout contains no `deep-agent/` directory or use of `AGENT_URL`. The current code has model explanations/classification; do not promise agent chat until its code or service is supplied and tested. The intended product document is not proof that every planned feature exists.

## 11. Security and reliability checklist for interviews

- Authenticate users and authorize access to each organization's analysis.
- Confirm that Clerk token claims and Supabase third-party auth are configured correctly.
- Verify RLS for two test organizations, including all server actions and privileged writes.
- Keep secret keys server-side; don't copy service keys into client components or documentation.
- Limit downloaded archive size and time, handle GitHub rate limits and avoid treating arbitrary URLs as allowed hosts.
- Treat repository contents as untrusted model input; enforce tool/permission boundaries in application code.
- Account for interrupted pipelines, repeated execution, partial writes and stale analyses.
- Measure model costs and latency, test factuality, and avoid logging sensitive source into traces without a retention policy.

These are review topics. The initial setup has not established a complete security audit.

## 12. How to discuss alternatives

Postgres supports relations, constraints and RLS; MongoDB can be a valid document-oriented choice when access patterns fit. ts-morph reduces compiler API plumbing compared with using it directly; it still needs adapters for framework conventions. React Flow gives diagram interactions, while custom SVG affords more control at greater implementation cost. Managed services accelerate a prototype but introduce cost and vendor and network dependencies.

## 13. Debugging by symptom

- Server immediately stops: read the missing variable names from its startup error; check `.env.local` and restart.
- Sign-in or organization fails: check matching Clerk development keys, organization settings and session claims.
- Data access denied: check Clerk/Supabase third-party integration, role and org claims, migrations and RLS for the test user.
- Analysis fails: check the public GitHub URL, rate limits, commit/archive fetch, stage errors and parser coverage.
- Explanation fails: check the Gemini key, billing and access to the configured model; inspect the server error and optional tracing state.
- Chat missing: the separate agent directory is absent in this checkout; don't repeatedly change credentials to fix missing code.

Never paste tokens, full database connection strings or private repository contents into public issues.

## 14. Interview pitch

“Cartograph is a tutorial-based tool I set up and studied to understand how a JS/TS repository can be turned into a dependency graph. The application resolves a public GitHub repo to a commit, parses supported source relationships, stores organization-scoped analysis in Supabase, and displays a React Flow map. AI explanations use selected graph and source context, with caching and optional tracing. I would validate parser coverage, tenant access, model accuracy and failure handling before claiming production readiness.”

Finish by explaining your own specific contribution, an issue you investigated, the evidence you collected, and a tradeoff you can defend.
