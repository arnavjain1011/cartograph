# Technology choices and tradeoffs

These are plausible engineering tradeoffs, not claims about the original author's private reasons.

| Technology | Role | Alternative and tradeoff |
| --- | --- | --- |
| Next.js and React | Pages, server actions and interactive UI together | React plus Express gives independent deployments but more integration |
| TypeScript and ts-morph | Typed app code and TypeScript AST access | Raw compiler API offers control with more plumbing; regex is simpler but unreliable for language syntax |
| React Flow and dagre | Interactive graph and layout | Custom SVG gives control but requires more editor and interaction work |
| Clerk | Authentication, sessions and organizations | Implementing auth yourself increases control and security responsibility |
| Supabase/Postgres | Relational storage, RLS and realtime | Custom Postgres plus server/WebSocket infrastructure gives control with more operations |
| Gemini via OpenAI-compatible SDK | Model-based explanation and classification | Another provider or local model may change quality, cost, privacy and latency |
| LangSmith | Optional AI tracing | Other observability tools or structured logs; traces need privacy and retention decisions |

**Why use a parser before AI?** Static analysis extracts supported source relationships reproducibly; the model can explain that context but should not be trusted to invent graph edges. Static analysis has limits: dynamic runtime behavior, unsupported imports, resolution rules and excluded files can be missing.

**Why RLS?** Database policies add a row-level restriction based on the caller's organization claim. It complements server authorization; a privileged Supabase secret key may bypass RLS, so every admin write needs deliberate authorization and tenant scoping.

**Why cache model output?** Repeated equivalent explanations can avoid calls and latency. Cache invalidation must account for input, prompt and model versions; cache keys alone do not ensure the explanation is correct.
