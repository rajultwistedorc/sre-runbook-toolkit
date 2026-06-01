#!/usr/bin/env bash
set -euo pipefail

DEPLOY_DIR="${DEPLOY_DIR:-/opt/app}"
PREVIOUS_TAG="${1:-previous}"

log() { echo "[$(date -Iseconds)] $*"; }

if [[ ! -d "$DEPLOY_DIR" ]]; then
  log "Deploy directory not found: $DEPLOY_DIR"
  exit 1
fi

cd "$DEPLOY_DIR"

if [[ -f docker-compose.yml ]]; then
  log "Rolling back Docker Compose to tag $PREVIOUS_TAG"
  export IMAGE_TAG="$PREVIOUS_TAG"
  docker compose pull
  docker compose up -d --remove-orphans
elif [[ -d .git ]]; then
  log "Rolling back git deployment"
  git fetch --tags
  git checkout "$PREVIOUS_TAG"
else
  log "No supported deployment method found"
  exit 1
fi

log "Rollback complete"
