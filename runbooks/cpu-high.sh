#!/usr/bin/env bash
# Runbook: investigate and remediate high CPU usage
set -euo pipefail

THRESHOLD="${CPU_THRESHOLD:-80}"
LOG_FILE="${LOG_FILE:-/var/log/runbooks/cpu-high.log}"
mkdir -p "$(dirname "$LOG_FILE")"

log() { echo "[$(date -Iseconds)] $*" | tee -a "$LOG_FILE"; }

log "=== CPU High Runbook started (threshold=${THRESHOLD}%) ==="

CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print int($2 + $4)}' || echo 0)
log "Current CPU usage: ${CPU_USAGE}%"

if [[ "$CPU_USAGE" -lt "$THRESHOLD" ]]; then
  log "CPU below threshold. No action required."
  exit 0
fi

log "Top CPU consumers:"
ps aux --sort=-%cpu | head -n 11 | tee -a "$LOG_FILE"

OFFENDER=$(ps aux --sort=-%cpu | awk 'NR==2 {print $2}')
CMD=$(ps -p "$OFFENDER" -o comm= 2>/dev/null || echo "unknown")
log "Highest PID: $OFFENDER ($CMD)"

if [[ "${AUTO_REMEDIATE:-false}" == "true" ]] && [[ "$CMD" != "systemd" ]] && [[ "$CMD" != "sshd" ]]; then
  log "Sending SIGTERM to PID $OFFENDER"
  kill -15 "$OFFENDER" || true
  sleep 5
  if kill -0 "$OFFENDER" 2>/dev/null; then
    log "SIGKILL on PID $OFFENDER"
    kill -9 "$OFFENDER" || true
  fi
fi

log "=== CPU High Runbook complete ==="
