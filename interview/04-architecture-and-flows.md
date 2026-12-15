# Architecture and data flows

```mermaid
flowchart LR
  Browser[Browser: React Flow] --> Next[Next.js server components and actions]
  Browser --> Clerk[Clerk session]
  Next --> Clerk
  Next --> GH[GitHub public repository]
  Next --> Parser[ts-morph parser and graph logic]
  Next --> DB[Supabase Postgres and RLS]
  Next --> AI[Gemini]
  AI -. optional traces .-> LS[LangSmith]
  Browser <--> DB
```

The arrows are a conceptual overview based on code, not evidence of a successful full live run.

## Ingestion

The user submits a GitHub repository. The app checks authentication and organization context, records a submission and claims/starts an analysis. `lib/pipeline/github.ts` parses public GitHub repository URLs, resolves HEAD to a commit SHA and fetches an archive for that same SHA. It enforces an archive size limit and timeouts. Pinning the SHA prevents the map from silently mixing two different versions if HEAD moves during a run.

The pipeline extracts and parses source, resolves imports, derives graph data and writes the analysis through privileged server code. Check `lib/pipeline/run.ts` and `store.ts` for actual stages and persistence. Progress is shown by the client using Supabase realtime and state reads.

## Viewing

The analysis page reads permitted stored rows and reconstructs graph data. `lib/graph/` computes views, grouped directories and reachability; React Flow renders the map. A dependency arrow's meaning depends on the parser's source and target definitions—inspect code before describing it as “breaks” or as proof of runtime behavior.

## Explanation

A server action reads analysis context through the user's Supabase client/RLS. For file explanations, the application fetches source at the analysed commit, compares its hash with the stored hash, builds a prompt and calls Gemini on cache miss. AI output is probabilistic: real parsed context helps grounding but does not guarantee truth. Cache keys include task, model, prompt version and input; optional LangSmith tracing observes calls.

## Separate services and failures

Clerk issues identity/session claims; Supabase stores data and enforces RLS; Gemini creates text; LangSmith optionally records traces. A successful parser script does not prove auth, realtime, database migration or model usage works end to end. Review retries, source-download failures, rate limits, access policies, model cost and stale data.
