# Study plan and resume preparation

## Week 1: operate and trace

1. Create a development Clerk app and Supabase project; understand `.env.local` and connect the services.
2. Sign up, create/activate an organization, analyze a small public JS/TS repo and record the actual outcome.
3. Trace a submitted URL through `app/(workspace)/actions.ts` and `lib/pipeline/` to persisted rows.
4. Trace one import through parser extraction, resolution and graph creation. Inspect unresolved/unsupported cases.
5. Trace how the analysis is read and rendered as a React Flow map; understand grouping and reachability.
6. Explain user-scoped Supabase clients, the admin client, JWT claims and RLS. Draw trust boundaries.
7. Explain the app in two minutes and answer the first ten interview questions without notes.

## Week 2: applied AI and backend depth

1. Trace a file explanation from UI to server action, source hash check, cache and Gemini call.
2. Study prompts, model names, structured outputs, caching, tracing, injection and evaluation.
3. Test service failures, rate limits and re-analysis on development data; document results.
4. Create cross-organization authorization cases and think through privileged writes.
5. Compare parser vs LLM, Next.js vs Express and Postgres vs MongoDB with real tradeoffs.
6. Make one improvement and verify it if you choose to develop the project further.
7. Practice a mock interview: problem, diagram, one request, one failure, your own contribution.

## Resume

This repository is based on a tutorial. A truthful entry might say: “Configured and studied a tutorial-based codebase mapping application using Next.js, Supabase and AST parsing; investigated its source ingestion and model explanation flows.” Replace or expand this only with things you actually completed. Never invent production usage, benchmarks, authorship, deployments or results.
