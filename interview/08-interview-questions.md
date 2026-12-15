# Interview questions with answers

Practice explaining each answer in your own words and point to the source file. A source-code observation is not proof of full deployment or end-to-end behavior.

### 1. What problem does the application solve?
It helps developers explore an unfamiliar JS/TS codebase by mapping files and dependencies and providing model-assisted explanations. It may make navigation easier, but no measured time savings have been established.

### 2. What is an AST?
An abstract syntax tree is a structured representation of source syntax. The project uses ts-morph to access TypeScript compiler structures and extract supported imports and related facts; `lib/parser/` is the place to inspect exact coverage. AST analysis is more robust than matching arbitrary source with regex, but still depends on supported language and resolution rules.

### 3. What are graph nodes and edges?
A file can be represented as a node and a dependency relationship as a directed edge. The source and target direction must be checked in the actual parser/graph code. A computed reachability path represents the graph's known relationships, not a guarantee of runtime failure.

### 4. Why resolve a GitHub commit before downloading?
`lib/pipeline/github.ts` resolves HEAD to a SHA, then requests the archive at that exact commit. This gives the analysis a consistent source version even if the branch advances during download. The app limits archive size and uses network timeouts.

### 5. Why use deterministic parsing and an LLM together?
The parser builds the supported relationships from source; the model turns selected context into a readable explanation. This reduces reliance on invented graph structure, but a generated explanation can still be wrong or incomplete. Verify the context and validate answers.

### 6. How do model explanations work?
Server actions first read accessible stored analysis context. For a file, source is fetched at the analyzed commit and compared to the stored content hash. On a cache miss the worker logic builds a prompt, calls the configured Gemini model, and stores an answer. Inspect `app/(workspace)/analyses/[id]/actions.ts` and `lib/ai/tasks.ts`.

### 7. Why hash source?
A content hash helps check that the fetched bytes match what was analyzed. If the bytes differ, explaining them as if they were the mapped source would be misleading. A hash does not by itself establish that the code is safe or the analysis complete.

### 8. What is the cache key based on?
The code hashes task, prompt version, model and input. Changing any of those can produce a different key and avoid some stale reuse. Correct cache design also requires tenant isolation and complete inputs; do not assume a cache hit means the result is factually correct.

### 9. What is row-level security?
RLS uses database policies to decide which rows a query can access, based here on organization-related JWT claims. It supplements application checks. A server using a privileged secret key may bypass RLS, so privileged paths must verify and scope every write.

### 10. How do Clerk and Supabase work together?
Clerk authenticates the user and issues a session token. Supabase must be configured to trust the Clerk issuer; the client supplies the token so RLS can read claims. The app requires organization context and an `org_name` claim. Test cross-organization isolation explicitly.

### 11. Why are publishable and secret keys different?
A publishable Supabase key is intended for clients and depends on RLS and grants to restrict data. A secret key is privileged and belongs only in trusted server environments. `NEXT_PUBLIC_` values may be shipped to the browser.

### 12. How does the map support large codebases?
The graph/view code groups or folds directories and computes a view that React Flow displays. This reduces visual clutter, but large datasets still have parsing, storage, layout and rendering costs. Benchmark actual cases instead of assuming unlimited scalability.

### 13. Is the app a RAG or multi-agent system?
It constructs prompts from parsed graph context and source, but the inspected implementation does not establish a vector database or agentic chat service. Avoid claiming a multi-agent system, RAG pipeline, or a working missing `deep-agent/` service.

### 14. What happens if the model or GitHub fails?
Failures can happen after an analysis is submitted. Examine progress state, the server logs and actual error handling. Timeouts and GitHub rate limits matter; retries should avoid duplicating writes and should report the correct analysis state.

### 15. How would you evaluate the AI feature?
Create representative code repositories and known dependency facts, then check explanation factuality, links to actual files, missing relationships, prompt injection resilience, latency, cost, and cache hits. Compare versions on the same cases; use human review for nuanced correctness.

### 16. How would you test authorization?
Use separate test users in separate test organizations. Attempt legitimate reads and writes as well as cross-organization access to analyses, files and caches. Verify both normal RLS clients and every privileged admin path; never test against real user data without authorization.

### 17. How does this differ from Express + MongoDB?
Next.js includes UI and server entry points in one app; Express is a separate server framework. Postgres has relational constraints, joins and RLS; MongoDB uses documents and has different modeling tradeoffs. Both can build similar products with deliberate design.

### 18. What did you personally build?
Explain the repository is tutorial-based, then describe the setup, checks and code changes you actually performed. Do not claim architecture, production usage, performance improvements or features you have not implemented and verified.

### 19. What would you improve next?
After completing setup and baseline tests: evaluate parser coverage, enforce limits and permissions, test tenant isolation and job recovery, add reproducible LLM evaluation, and improve operational visibility. Prioritize based on evidence from real test cases.

### 20. How would you investigate a discrepancy in the graph?
Reproduce it on a specific commit, check parser coverage and unresolved imports, inspect module resolution and adapter handling, compare the underlying source, then add a focused regression test. Clearly state any unsupported syntax or runtime dependency.
