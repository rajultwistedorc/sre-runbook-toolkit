#!/usr/bin/env bash
set -euo pipefail

TITLE="${1:-Untitled Incident}"
OUT="${2:-incident-report-$(date +%Y%m%d-%H%M%S).md}"

cat > "$OUT" <<EOF
# Incident Report: ${TITLE}

**Date:** $(date -Iseconds)
**Author:** ${USER}
**Severity:** P2

## Summary


## Timeline (UTC)

| Time | Event |
|------|-------|
| $(date -u +%H:%M) | Incident detected |
| | Investigation started |
| | Mitigation applied |
| | Service restored |

## Impact


## Root Cause


## Resolution


## Action Items

- [ ] 
- [ ] 

## Lessons Learned


EOF

echo "Created $OUT"
