#!/usr/bin/env bash
set -euo pipefail

# Manual rollback helper.
# Usage: deploy/rollback.sh staging
#        deploy/rollback.sh production

ENVIRONMENT="${1:-staging}"
APP_DIR="${APP_DIR:-$(pwd)}"
PREVIOUS_TAG_FILE="${APP_DIR}/.deploy_${ENVIRONMENT}_previous_tag.bak"

if [ ! -f "$PREVIOUS_TAG_FILE" ]; then
  echo "No rollback snapshot found for ${ENVIRONMENT}."
  exit 1
fi

PREV_TAG="$(cat "$PREVIOUS_TAG_FILE")"
export IMAGE_TAG="$PREV_TAG"

docker compose -f "${APP_DIR}/docker-compose.yml" -f "${APP_DIR}/deploy/compose.deploy.yml" up -d backend frontend

echo "Rollback complete for ${ENVIRONMENT}. Running tag: ${PREV_TAG}"
