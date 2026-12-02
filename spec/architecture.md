# Architecture

## Stack
- FastAPI + SQLAlchemy + SQLite dev, Postgres-ready via `DATABASE_URL`.
- React/Vite operator console.
- One LLM adapter: router0 (smallTech's OpenAI-compatible gateway at https://api.router0.smalltech.in/v1, key `ROUTER0_API_KEY`, Claude models such as `claude-haiku-5-5`). Without a key, or when the call fails, report intelligence falls back to the deterministic summary, so demos work without live keys.
- Resilient job state machine persisted in DB: queued → awaiting_approval → running → paused/failed/retrying/completed.

## Agent topology
Supervisor plans audit stages, Recon models business/app surface, Safety Policy blocks risky actions, Evidence Collector stores artifacts, Reporter maps findings to OWASP/compliance language, Cost Governor tracks budget and approval gates.
