#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   deploy/deploy.sh staging
#   deploy/deploy.sh production
# Required env vars:
#   BACKEND_IMAGE, FRONTEND_IMAGE, IMAGE_TAG
# Optional env vars:
#   APP_DIR (defaults to current dir)

ENVIRONMENT="${1:-staging}"
APP_DIR="${APP_DIR:-$(pwd)}"

cd "$APP_DIR"

# Track previous tag for rollback.
PREVIOUS_TAG_FILE=".deploy_${ENVIRONMENT}_previous_tag"
if [ -n "${IMAGE_TAG:-}" ]; then
  if [ -f "$PREVIOUS_TAG_FILE" ]; then
    cp "$PREVIOUS_TAG_FILE" "${PREVIOUS_TAG_FILE}.bak"
  fi
fi

# Pull and run the new release.
export BACKEND_IMAGE FRONTEND_IMAGE IMAGE_TAG

docker compose -f docker-compose.yml -f deploy/compose.deploy.yml pull backend frontend
docker compose -f docker-compose.yml -f deploy/compose.deploy.yml up -d backend frontend

# Basic smoke check from host namespace.
if curl -fsS http://localhost:8000/health >/dev/null; then
  echo "$IMAGE_TAG" > "$PREVIOUS_TAG_FILE"
  echo "Deploy to $ENVIRONMENT succeeded with tag $IMAGE_TAG"
  exit 0
fi

echo "Health check failed after deploy, triggering rollback"
if [ -f "${PREVIOUS_TAG_FILE}.bak" ]; then
  PREV_TAG="$(cat "${PREVIOUS_TAG_FILE}.bak")"
  IMAGE_TAG="$PREV_TAG" docker compose -f docker-compose.yml -f deploy/compose.deploy.yml up -d backend frontend
  echo "Rolled back to tag $PREV_TAG"
else
  echo "No previous tag found. Manual intervention required."
fi

exit 1
