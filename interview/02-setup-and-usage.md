# Setup and how to use the application

## Prerequisites

Node.js, npm, and the project's pinned pnpm version; a Clerk development application with Organizations enabled; a Supabase development project; and an OpenAI API key for AI explanations. LangSmith is optional when tracing is off. Model availability and API billing depend on your OpenAI account.

The project uses pnpm 10.32.1. If your installed pnpm works, run `pnpm install --frozen-lockfile`. On the setup machine, the older Corepack signing keys failed, so dependencies were installed with:

```bash
npx --yes pnpm@10.32.1 install --frozen-lockfile
```

`.env.local` is created from `.env.example` and is ignored by Git. Never paste secrets in a chat or commit them.

## Variables

| Variable | What it is |
| --- | --- |
| `NEXT_PUBLIC_CLERK_PUBLISHABLE_KEY` | Public key identifying the Clerk application |
| `CLERK_SECRET_KEY` | Server-only Clerk credential |
| `NEXT_PUBLIC_CLERK_SIGN_IN_URL`, `NEXT_PUBLIC_CLERK_SIGN_UP_URL` | Local sign-in and sign-up paths |
| `NEXT_PUBLIC_CLERK_SIGN_IN_FALLBACK_REDIRECT_URL`, `NEXT_PUBLIC_CLERK_SIGN_UP_FALLBACK_REDIRECT_URL` | Paths after authentication |
| `NEXT_PUBLIC_SUPABASE_URL` | Supabase project URL |
| `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` | Client-safe project key; access still depends on RLS |
| `SUPABASE_SECRET_KEY` | Privileged server-only key; never expose in browser |
| `OPENAI_API_KEY` | Needed when invoking model explanations or classification |
| `LANGSMITH_TRACING`, `LANGSMITH_API_KEY`, `LANGSMITH_PROJECT`, `LANGSMITH_ENDPOINT` | Optional tracing configuration; set tracing to `false` if unused |
| `AGENT_URL` | Present in the example but no application reference was found in the checkout; separate `deep-agent/` directory is absent |

The app's `lib/env.ts` startup assertion requires the Clerk and Supabase values and four route/redirect values. OpenAI is checked lazily when an AI function is used. LangSmith tracing is disabled if the flag is not `true` or its key is missing.

## Connect services

Create a dedicated Supabase development project and a dedicated Clerk development app. Enable Clerk Organizations and configure Clerk's third-party integration with Supabase so Supabase accepts Clerk session tokens. The app also expects `org_name` in Clerk session claims (`"org_name": "{{org.name}}"`), as reported by its workspace code; integration may require a role claim. Apply the checked-in Supabase migrations to the correct empty development project after reviewing them. Do not use production data or a shared existing database without understanding the consequences.

Supabase dashboard → project Settings → API Keys provides the publishable and secret keys; the project URL is in the dashboard. Clerk dashboard → API Keys provides the matching development publishable and secret keys. OpenAI API keys come from the OpenAI platform, not from a ChatGPT subscription. API usage may be billed separately. Add values directly to `.env.local`.

## Run

```bash
npx --yes pnpm@10.32.1 dev
```

Open the URL printed by Next.js. If port 3000 is busy, it selects another port. Sign up with the Clerk development app, activate or create an organization, and submit the URL of a public GitHub JS/TS repository. Follow analysis progress, then explore the map and explanations. The full signed-in workflow has not yet been verified in this setup.

Useful commands:

```bash
npx --yes pnpm@10.32.1 lint
node scripts/parse.ts .
npx --yes pnpm@10.32.1 build
```

`node scripts/parse.ts .` parses the local directory without the hosted services. Startup, database migrations, sign-in and AI calls still require their own verification.
