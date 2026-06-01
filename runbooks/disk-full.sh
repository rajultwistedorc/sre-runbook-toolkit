#!/usr/bin/env bash
# Runbook: disk cleanup when usage exceeds threshold
set -euo pipefail

THRESHOLD="${DISK_THRESHOLD:-90}"
LOG_FILE="${LOG_FILE:-/var/log/runbooks/disk-full.log}"
mkdir -p "$(dirname "$LOG_FILE")"

log() { echo "[$(date -Iseconds)] $*" | tee -a "$LOG_FILE"; }

USAGE=$(df / | tail -1 | awk '{gsub(/%/,""); print $5}')
log "Root disk usage: ${USAGE}%"

if [[ "$USAGE" -lt "$THRESHOLD" ]]; then
  log "Disk usage acceptable."
  exit 0
fi

log "Cleaning package caches and old logs..."
apt-get clean -y 2>/dev/null || true
journalctl --vacuum-time=3d 2>/dev/null || true
find /var/log -type f -name "*.gz" -mtime +14 -delete 2>/dev/null || true
find /tmp -type f -atime +7 -delete 2>/dev/null || true

AFTER=$(df / | tail -1 | awk '{gsub(/%/,""); print $5}')
log "Disk usage after cleanup: ${AFTER}%"
df -h / | tee -a "$LOG_FILE"

if [[ "$AFTER" -ge "$THRESHOLD" ]]; then
  log "WARNING: still above threshold after cleanup"
  exit 1
fi
