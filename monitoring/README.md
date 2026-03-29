# Monitoring and Logging Stack

This folder contains configuration used by docker-compose for observability.

- prometheus/prometheus.yml: Scrapes backend metrics and cadvisor metrics.
- loki/loki-config.yml: Loki single-binary log storage config.
- promtail/promtail-config.yml: Reads Docker JSON logs and ships them to Loki.

## Startup

Use docker-compose from repository root:

```bash
docker compose up -d prometheus grafana loki promtail cadvisor
```

## Access

- Prometheus: http://localhost:9090
- Grafana: http://localhost:3001
  - Username/password from .env (GRAFANA_ADMIN_USER/GRAFANA_ADMIN_PASSWORD)
- Loki: http://localhost:3100

## Note for Windows/macOS hosts

Promtail path mounts may vary depending on Docker Desktop filesystem mapping.
If Docker log files are not visible in Grafana Loki, update the promtail __path__ label to your host path mapping.
