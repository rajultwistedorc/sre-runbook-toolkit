#!/usr/bin/env bash
# Runbook: mitigate database connection pool exhaustion
set -euo pipefail

DB_HOST="${DB_HOST:-127.0.0.1}"
DB_PORT="${DB_PORT:-5432}"
MAX_CONNECTIONS="${MAX_CONNECTIONS:-100}"
LOG_FILE="${LOG_FILE:-/var/log/runbooks/db-pool.log}"
mkdir -p "$(dirname "$LOG_FILE")"

log() { echo "[$(date -Iseconds)] $*" | tee -a "$LOG_FILE"; }

if ! command -v psql >/dev/null; then
  log "psql not installed; simulating connection check via ss"
  CONN_COUNT=$(ss -tn state established "( sport = :${DB_PORT} )" 2>/dev/null | wc -l)
else
  CONN_COUNT=$(PGPASSWORD="${PGPASSWORD:-}" psql -h "$DB_HOST" -p "$DB_PORT" -U "${PGUSER:-postgres}" -tAc \
    "SELECT count(*) FROM pg_stat_activity WHERE datname IS NOT NULL;" 2>/dev/null || echo 0)
fi

log "Active DB connections: $CONN_COUNT (max $MAX_CONNECTIONS)"

if [[ "$CONN_COUNT" -lt $((MAX_CONNECTIONS * 80 / 100)) ]]; then
  log "Pool utilization normal."
  exit 0
fi

log "Listing long-running queries (>60s):"
if command -v psql >/dev/null; then
  psql -h "$DB_HOST" -p "$DB_PORT" -U "${PGUSER:-postgres}" -c \
    "SELECT pid, now() - query_start AS duration, query FROM pg_stat_activity WHERE state = 'active' AND now() - query_start > interval '60 seconds';" \
    | tee -a "$LOG_FILE" || true
fi

if [[ "${TERMINATE_IDLE:-false}" == "true" ]] && command -v psql >/dev/null; then
  log "Terminating idle in transaction sessions"
  psql -h "$DB_HOST" -p "$DB_PORT" -U "${PGUSER:-postgres}" -c \
    "SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE state = 'idle in transaction' AND query_start < now() - interval '5 minutes';" \
    | tee -a "$LOG_FILE" || true
fi

log "Runbook complete"
