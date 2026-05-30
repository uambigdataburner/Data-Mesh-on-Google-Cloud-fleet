#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <contract_path>" >&2
  exit 2
fi

CONTRACT_PATH="$1"

if [[ ! -f "$CONTRACT_PATH" ]]; then
  echo "Contract file not found: $CONTRACT_PATH" >&2
  exit 2
fi

API_URL="${CONTRACT_API_URL:-https://contract-publisher-owjo6liqja-lm.a.run.app}"

SERVICE_ACCOUNT="${CONTRACT_IMPERSONATE_SERVICE_ACCOUNT:-fleet-domain@pr-bigdata-2026-data-mesh.iam.gserviceaccount.com}"

echo "Using SA: $SERVICE_ACCOUNT"

TOKEN="$(gcloud auth print-identity-token \
  --audiences="$API_URL" \
  --impersonate-service-account="$SERVICE_ACCOUNT")"

curl -sS -X POST "${API_URL%/}/contracts/validate" \
  -H "Authorization: Bearer $TOKEN" \
  -F "file=@${CONTRACT_PATH};type=application/x-yaml"

echo