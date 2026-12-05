# Architecture

## Stack
- FastAPI + SQLAlchemy + SQLite dev, Postgres-ready via `DATABASE_URL`.
- React/Vite operator console.
- One LLM adapter: router0 (smallTech's OpenAI-compatible gateway at https://api.router0.smalltech.in/v1, key `ROUTER0_API_KEY`, Claude models such as `claude-haiku-5-5`). Without a key, or when the call fails, report intelligence falls back to the deterministic summary, so demos work without live keys.
- Resilient job state machine persisted in DB: queued → awaiting_approval → running → paused/failed/retrying/completed.

## Agent topology
Supervisor plans audit stages and coordinates specialist agents. Recon models business/app surface; Threat Analyst and Red Team reason over evidence; Remediation Engineer converts findings into fixes; Compliance Mapper maps controls; Evidence QA blocks unsupported claims; Reporter writes client-safe output. Safety Policy blocks risky actions, Evidence Collector stores artifacts, and Cost Governor tracks budget and approval gates.

## Authenticated testing boundary
Authenticated testing stores credential stubs only: username, role, allowed use, and an external secret reference. Secrets are not stored in the app database or returned to the browser. The Phase 4 workflow creates scope rules and auth-session profiles, then runs dry-run form review only; live authenticated submissions remain blocked until a later explicit approval mechanism is implemented.
