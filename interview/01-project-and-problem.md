# What is Cartograph?

Cartograph aims to help developers understand an unfamiliar JavaScript or TypeScript codebase. Given a public GitHub repository, it downloads a particular commit, parses source files and imports, stores the resulting dependency graph, and presents an interactive map. It can use an OpenAI model to explain a file or folder using source and graph context.

Imagine inheriting a codebase with hundreds of files. Before changing an authentication helper, you want to know what imports it and which parts might be affected. Manually opening files one at a time is slow. A dependency map gives you a starting point; graph traversal can help explore upstream and downstream relationships. The graph is based on the parser's supported syntax and resolution, so it must not be mistaken for proof of every runtime dependency or guarantee that a change is safe.

**Real-world value:** help people navigate architecture and reason about potential impact. No measured productivity improvement, user count or production scale is established by this checkout.

**Current source vs README claims:** source includes AST parsing, a pipeline, a graph UI and file/folder explanations. The README also advertises agentic chat and `.env.example` mentions `deep-agent/`; that directory and an agent chat implementation were not found in the checkout. `AGENT_URL` is not referenced by the inspected application source. Treat chat as unverified/missing, not a working feature.

**30-second honest pitch:** “I set up and studied a tutorial-based developer tool that turns a public JS/TS repository into a dependency graph. I explored how it parses imports, isolates organization data with Supabase, and uses source context to generate explanations. My own contribution was [state exactly what you actually did].”
