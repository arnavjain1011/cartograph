# AI, grounding and observability

The graph originates from parser output, not model-generated edges. For a file, a server action loads its actual stored context, fetches source at the analysed commit and compares a content hash before calling `explainFile`. `classifyFile` uses structured output to assign only permitted non-structural roles; convention-derived structural roles are treated separately. The UI labels model-derived information. Folder explanation uses stored graph context.

`lib/ai/client.ts` defines pinned model names and constructs the OpenAI client lazily. Availability and permissions for those exact model snapshots must be verified with your own API account. `lib/ai/tasks.ts` calculates a SHA-256 cache key from task, prompt version, model and input; on a hit it can avoid a model call. This is an optimization, not evidence the answer is correct.

LangSmith tracing is optional: if tracing is not enabled or the API key is absent, the code reports tracing as off and can still call the model. Trace policies must account for source code and other sensitive data. LLM output can hallucinate, omit important behavior or follow malicious instructions embedded in source. A good evaluation uses known repositories and checks factual claims, supported references, response quality, safety, latency, cost and cache behavior.

The checkout references `AGENT_URL` and a missing `deep-agent/` service in its example environment. No agent chat implementation was found under the inspected app, components or lib directories. Do not describe that capability as operational until the missing implementation is located and tested.
