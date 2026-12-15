# Cartograph

**Explore a codebase as a dependency map.** Cartograph analyzes a public JavaScript or TypeScript repository, extracts supported file relationships from source code, and presents an interactive graph. It can use an AI model to explain files and folders in their parsed context.

> This repository is based on the [Cartograph tutorial project](https://github.com/adrianhajdin/cartograph) by Adrian Hajdin / JavaScript Mastery. This copy adds setup and interview-study documentation. Project behavior should be verified for your own environment before relying on it.

## What it does

- Resolves a public GitHub repository to a specific commit and analyzes supported source files.
- Builds a dependency graph using `ts-morph` and project-specific resolution and framework conventions.
- Renders a navigable map using React Flow and graph layout tools.
- Stores organization-scoped analyses in Supabase Postgres with row-level security.
- Uses Google Gemini to explain files or folders and classify eligible files; caches answers and can trace AI calls through LangSmith.

The map represents what the parser supports and resolves; it is not a guarantee that every runtime dependency is represented. AI-generated explanations can be incorrect and need human review.

**Current limitation:** The original project README describes an agent chat and `.env.example` mentions a `deep-agent/` service. That service and a corresponding `AGENT_URL` integration were not found in this checkout, so chat should be treated as unavailable until its implementation is supplied and verified.

## Architecture

```mermaid
flowchart LR
  Browser[Browser: React and React Flow] --> Next[Next.js pages and server actions]
  Next --> Clerk[Clerk identity and organizations]
  Next --> GitHub[GitHub public repository at a pinned commit]
  Next --> Parser[ts-morph parser and graph logic]
  Next --> Supabase[Supabase Postgres and RLS]
  Browser <--> Supabase
  Next --> Gemini[Gemini explanations]
  Gemini -. optional tracing .-> LangSmith[LangSmith]
```

## Technology

| Layer | Technology | Purpose |
| --- | --- | --- |
| Web application | Next.js, React, TypeScript | UI, server components and server actions |
| Code analysis | TypeScript compiler API through ts-morph | Extract supported source relationships |
| Graph visualization | React Flow, dagre | Navigate and lay out dependency graphs |
| Identity | Clerk | User sign-in and organization context |
| Data and realtime | Supabase, PostgreSQL | Persist analyses, enforce RLS and provide progress updates |
| AI | Gemini via the OpenAI-compatible SDK | Explain and classify files and folders |
| Observability | LangSmith | Optional AI tracing |

## Getting started

### Prerequisites

- Node.js and npm, plus the project's pinned pnpm version (`10.32.1`).
- A **Clerk development application** with Organizations enabled.
- A **Supabase development project** configured to trust the Clerk application.
- A **Google Gemini API key** with access to the model configured in `lib/ai/client.ts` for AI features.
- A LangSmith account and key only if AI tracing is enabled.

Gemini API usage and model access depend on your Google account and plan; usage may incur charges. Use dedicated development resources and avoid applying migrations to a database containing unrelated data.

### Install and configure

Clone your copy of this repository, then:

```bash
cd cartograph
npx --yes pnpm@10.32.1 install --frozen-lockfile
cp .env.example .env.local
```

If pnpm 10.32.1 is already installed, `pnpm install --frozen-lockfile` also works. Add your development credentials to `.env.local`. It is ignored by Git; do not share or commit secrets.

| Variable | Purpose |
| --- | --- |
| `NEXT_PUBLIC_CLERK_PUBLISHABLE_KEY` | Clerk's public application key |
| `CLERK_SECRET_KEY` | Clerk's server-side secret |
| `NEXT_PUBLIC_CLERK_SIGN_IN_URL`, `NEXT_PUBLIC_CLERK_SIGN_UP_URL` | Sign-in and sign-up paths; defaults are in `.env.example` |
| `NEXT_PUBLIC_CLERK_SIGN_IN_FALLBACK_REDIRECT_URL`, `NEXT_PUBLIC_CLERK_SIGN_UP_FALLBACK_REDIRECT_URL` | Redirect paths; defaults are in `.env.example` |
| `NEXT_PUBLIC_SUPABASE_URL` | Supabase project URL |
| `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` | Supabase client key, protected by grants and RLS |
| `SUPABASE_SECRET_KEY` | Privileged Supabase server key; keep private |
| `GOOGLE_AI_API_KEY` | Required for Gemini explanations and classification |
| `LANGSMITH_TRACING`, `LANGSMITH_API_KEY`, `LANGSMITH_PROJECT`, `LANGSMITH_ENDPOINT` | Optional AI tracing; set tracing to `false` if not using it |
| `AGENT_URL` | Listed in the example, but no corresponding application integration was found in this checkout |

Set up [Clerk third-party authentication in Supabase](https://supabase.com/docs/guides/auth/third-party/clerk), ensure the Clerk session contains the necessary role and organization claims, and add the `org_name` custom claim expected by `app/(workspace)/page.tsx`. Review and apply the checked-in `supabase/migrations/` to your dedicated development project before using database features. Verify row-level policies using test users and organizations.

### Start the app

```bash
npx --yes pnpm@10.32.1 dev
```

Open the URL printed in the terminal, usually [http://localhost:3000](http://localhost:3000). Create a user in the configured Clerk app, activate an organization, and submit a public JS/TS repository for analysis.

## Useful commands

| Command | Purpose |
| --- | --- |
| `npx --yes pnpm@10.32.1 dev` | Start the Next.js development server |
| `npx --yes pnpm@10.32.1 build` | Create a production build |
| `npx --yes pnpm@10.32.1 lint` | Run ESLint |
| `node scripts/parse.ts .` | Parse this local checkout and print coverage |
| `node scripts/parse.ts <directory> --out <file>` | Parse a directory and serialize the result |

The application asserts Clerk and Supabase configuration at startup. The standalone parser can run without these service credentials.

## Project layout

```text
app/                  Next.js pages, layouts and server actions
components/           map, progress, explanations and other UI
lib/parser/           source walk, AST extraction and resolution
lib/graph/            graph traversal, folding and views
lib/pipeline/         GitHub ingestion and persistence stages
lib/ai/               model clients, prompts, caching and tracing
lib/supabase/         user-scoped and privileged database clients
supabase/migrations/  PostgreSQL schema, policies and functions
scripts/              command-line analysis and inspection tools
interview/            project study guides and interview questions
```

Start with the [interview guide](interview/README.md) for a beginner-friendly walkthrough and [project deep dive](interview/10-project-deep-dive.md) for data flows and interview preparation.

## Security and limitations

This project handles untrusted source code and privileged database operations. Before production use, review authorization in server actions, Supabase RLS and service-role writes; validate cross-organization isolation; set API quotas; and evaluate parser coverage and model output. The presence of RLS or structured prompts is not proof of complete security or accuracy.

The original checkout contained no license file. No additional license is asserted here; review the original project's terms before reuse or redistribution beyond GitHub's fork functionality.
