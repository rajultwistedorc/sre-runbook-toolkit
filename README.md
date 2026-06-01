# SRE Runbook Toolkit

Production-oriented shell runbooks for common operational incidents, health checks, alerting, and incident documentation.

## Runbook index

| Script | Purpose |
|--------|---------|
| `runbooks/cpu-high.sh` | CPU spike investigation and optional remediation |
| `runbooks/memory-leak.sh` | Memory pressure detection and service restart |
| `runbooks/disk-full.sh` | Automated disk cleanup with logging |
| `runbooks/service-down.sh` | Health check and auto-restart |
| `runbooks/db-connection-pool.sh` | Connection pool exhaustion mitigation |

## Usage

```bash
chmod +x runbooks/*.sh monitoring/*.sh scripts/*.sh
./monitoring/health-check.sh
AUTO_REMEDIATE=true ./runbooks/cpu-high.sh
./runbooks/service-down.sh nginx
./scripts/incident-report.sh "API latency spike"
make lint
```

## SRE practices

- Automate toil with idempotent scripts
- Log every action with timestamps
- Pair runbooks with monitors and alerts
- Conduct blameless postmortems (`docs/postmortem-template.md`)

## License

MIT
