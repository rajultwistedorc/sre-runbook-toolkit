#!/usr/bin/env bash
set -euo pipefail

LOG_PATH="${1:-/var/log/syslog}"
LINES="${2:-500}"

echo "=== Error summary: $LOG_PATH (last $LINES lines) ==="
tail -n "$LINES" "$LOG_PATH" 2>/dev/null | grep -iE 'error|fatal|exception|failed' | \
  sed 's/.*\(error\|fatal\|exception\|failed\).*/\L\0/I' | \
  awk '{print tolower($0)}' | sort | uniq -c | sort -rn | head -20

echo ""
echo "=== Top offending hosts/processes ==="
tail -n "$LINES" "$LOG_PATH" 2>/dev/null | awk '{print $5}' | sort | uniq -c | sort -rn | head -10
