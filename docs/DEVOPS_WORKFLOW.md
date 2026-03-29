# DevOps Workflow Diagram

```text
Developer Push/PR
      |
      v
GitHub Actions: CI-CD Workflow
      |
      +--> Lint (ruff)
      +--> Unit Tests (pytest)
      +--> Integration Tests (docker compose smoke)
      |
      v
Build Docker Images
      |
      v
Push Images to GHCR
      |
      v
Auto Deploy -> Staging (SSH + docker compose overlay)
      |
      +--> Health Check (/health)
      |      |
      |      +--> Pass -> keep release, mark previous tag
      |      +--> Fail -> auto rollback to previous tag
      |
      v
Manual Approval Gate (GitHub Environment: production)
      |
      v
Deploy -> Production (same script, immutable tag)
      |
      +--> Health Check + auto rollback on failure
      +--> Slack/Webhook notification on failures

Observability (always on):
- Prometheus scrapes backend /metrics + cadvisor
- Grafana dashboards for metrics
- Loki + Promtail for container logs
```
