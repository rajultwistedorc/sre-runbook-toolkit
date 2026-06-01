#!/usr/bin/env bash
set -euo pipefail

SEVERITY="${1:-warning}"
MESSAGE="${2:-No message}"
SLACK_WEBHOOK_URL="${SLACK_WEBHOOK_URL:-}"
PAGERDUTY_ROUTING_KEY="${PAGERDUTY_ROUTING_KEY:-}"

payload=$(cat <<EOF
{"text": "[${SEVERITY}] ${MESSAGE}"}
EOF
)

if [[ -n "$SLACK_WEBHOOK_URL" ]]; then
  curl -fsS -X POST -H 'Content-type: application/json' \
    --data "$payload" "$SLACK_WEBHOOK_URL"
  echo "Slack alert sent"
fi

if [[ -n "$PAGERDUTY_ROUTING_KEY" ]]; then
  curl -fsS -X POST https://events.pagerduty.com/v2/enqueue \
    -H 'Content-Type: application/json' \
    -d "{\"routing_key\":\"${PAGERDUTY_ROUTING_KEY}\",\"event_action\":\"trigger\",\"payload\":{\"summary\":\"${MESSAGE}\",\"severity\":\"${SEVERITY}\",\"source\":\"sre-runbook-toolkit\"}}"
  echo "PagerDuty alert sent"
fi
