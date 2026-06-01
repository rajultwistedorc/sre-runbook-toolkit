# Incident Response Playbook

## Severity levels

| Level | Description | Response time |
|-------|-------------|---------------|
| P1 | Full outage, data loss risk | 15 minutes |
| P2 | Major degradation | 30 minutes |
| P3 | Minor impact | 4 hours |
| P4 | Low priority | Next business day |

## Roles

- **Incident Commander** — coordinates response, communications
- **Operations** — runs runbooks, executes remediation
- **Communications** — status updates to stakeholders

## Workflow

1. **Detect** — alert fires or user report
2. **Triage** — assign severity, open incident channel
3. **Mitigate** — restore service (rollback, scale, restart)
4. **Resolve** — confirm monitors green for 30 minutes
5. **Postmortem** — blameless review within 48 hours

## Runbook index

| Symptom | Runbook |
|---------|---------|
| High CPU | `runbooks/cpu-high.sh` |
| Memory growth | `runbooks/memory-leak.sh` |
| Disk full | `runbooks/disk-full.sh` |
| Service down | `runbooks/service-down.sh <service>` |
| DB pool exhausted | `runbooks/db-connection-pool.sh` |

## Escalation

Use `monitoring/alert-handler.sh` for Slack/PagerDuty notifications.
