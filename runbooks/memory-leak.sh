#!/usr/bin/env bash
# Runbook: detect memory pressure and restart offending service
set -euo pipefail

THRESHOLD="${MEM_THRESHOLD:-85}"
SERVICE="${TARGET_SERVICE:-}"
LOG_FILE="${LOG_FILE:-/var/log/runbooks/memory-leak.log}"
mkdir -p "$(dirname "$LOG_FILE")"

log() { echo "[$(date -Iseconds)] $*" | tee -a "$LOG_FILE"; }

MEM_USED=$(free | awk '/Mem:/ {printf "%.0f", $3/$2 * 100}')
log "Memory usage: ${MEM_USED}%"

if [[ "$MEM_USED" -lt "$THRESHOLD" ]]; then
  log "Memory within limits."
  exit 0
fi

log "Top memory processes:"
ps aux --sort=-%mem | head -n 11 | tee -a "$LOG_FILE"

if [[ -z "$SERVICE" ]]; then
  SERVICE=$(ps aux --sort=-%mem | awk 'NR==2 {print $11}' | xargs basename)
fi

log "Restarting service: $SERVICE"
if command -v systemctl >/dev/null; then
  systemctl restart "$SERVICE" && log "Restarted via systemctl"
else
  log "systemctl unavailable; manual intervention required"
  exit 1
fi

log "Post-restart memory:"
free -h | tee -a "$LOG_FILE"
