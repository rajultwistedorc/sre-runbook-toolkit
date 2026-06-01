#!/usr/bin/env bash
# Runbook: health check and auto-restart failed services
set -euo pipefail

SERVICE="${1:-nginx}"
HEALTH_URL="${HEALTH_URL:-http://127.0.0.1/health}"
LOG_FILE="${LOG_FILE:-/var/log/runbooks/service-down.log}"
mkdir -p "$(dirname "$LOG_FILE")"

log() { echo "[$(date -Iseconds)] $*" | tee -a "$LOG_FILE"; }

check_service() {
  if command -v systemctl >/dev/null; then
    systemctl is-active --quiet "$SERVICE"
  else
    return 1
  fi
}

check_http() {
  curl -fsS --max-time 5 "$HEALTH_URL" >/dev/null 2>&1
}

log "Checking service: $SERVICE"

if check_service && { [[ -z "$HEALTH_URL" ]] || check_http; }; then
  log "Service healthy."
  exit 0
fi

log "Service unhealthy. Attempting restart..."
systemctl restart "$SERVICE"
sleep 3

if check_service; then
  log "Service recovered after restart."
  exit 0
fi

log "CRITICAL: service still down after restart"
exit 1
