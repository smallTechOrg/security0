#!/usr/bin/env bash
# Deploy Zer0 Vanguard (single combined container) to Cloud Run.
# Branch-aware: main -> prod service, any other branch -> dev service.
#
# Usage:
#   scripts/deploy.sh            # deploy current git branch
#   ENV=prod scripts/deploy.sh   # force prod service
#   ENV=dev  scripts/deploy.sh   # force dev service
set -euo pipefail

PROJECT="${GCP_PROJECT:-ai-agent-boilerplate0}"
REGION="${GCP_REGION:-us-central1}"

BRANCH="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo unknown)"
# Single-service deploy: everything goes to `zero-vanguard`, which the global
# HTTPS load balancer fronts. Override with SERVICE=... for a throwaway service.
SERVICE="${SERVICE:-zero-vanguard}"
ENV_TARGET="${ENV:-prod}"

echo "==> Project : $PROJECT"
echo "==> Region  : $REGION"
echo "==> Branch  : $BRANCH"
echo "==> Service : $SERVICE ($ENV_TARGET)"

# Non-secret runtime env. LLM calls go only through router0 (OpenAI-compatible gateway).
RUNTIME_ENV="ENVIRONMENT=$ENV_TARGET,CORS_ORIGINS=*,ROUTER0_MODEL=claude-haiku-5-5"

# The service runs as vanguard-run (infra repo, product_zero_vanguard.tf). UPI id and router0 key live in Secret
# Manager. --set-secrets replaces the whole set, so anything not listed (e.g. the retired OpenAI/Gemini keys) is no
# longer mounted. vanguard-router0-api-key is mounted only once it has an enabled version; until then the agents
# return their deterministic output.
RUNTIME_SA="vanguard-run@${PROJECT}.iam.gserviceaccount.com"
SECRETS="UPI_ID=vanguard-upi-id:latest"
if [[ -n "$(gcloud secrets versions list vanguard-router0-api-key --project "$PROJECT" --filter=state=ENABLED --limit=1 --format='value(name)' 2>/dev/null || true)" ]]; then
  SECRETS="${SECRETS},ROUTER0_API_KEY=vanguard-router0-api-key:latest"
else
  echo "==> No enabled version of vanguard-router0-api-key: live LLM agents stay off (deterministic output)."
fi

gcloud run deploy "$SERVICE" \
  --project "$PROJECT" \
  --region "$REGION" \
  --source . \
  --allow-unauthenticated \
  --port 8080 \
  --memory 2Gi \
  --cpu 2 \
  --timeout 300 \
  --concurrency 40 \
  --service-account "$RUNTIME_SA" \
  --set-env-vars "$RUNTIME_ENV" \
  --set-secrets "$SECRETS" \
  --labels "app=zero-vanguard,env=$ENV_TARGET,branch=$(echo "$BRANCH" | tr '/_' '--' | tr -cd 'a-z0-9-')"

URL="$(gcloud run services describe "$SERVICE" --project "$PROJECT" --region "$REGION" --format='value(status.url)')"
echo ""
echo "==> Deployed: $URL"
echo "==> Health : $URL/health"
