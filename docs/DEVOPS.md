# DevOps Runbook

This project is now DevOps-enabled with containerization, CI/CD, staging/production deployment, rollback automation, and observability.

## 1) Architecture Summary

- Backend: FastAPI app in backend/app.py.
- Frontend: Static HTML/CSS/JS served by Nginx in frontend/Dockerfile.
- Database: PostgreSQL service in docker-compose.yml.
- AI model runtime: Optional Ollama service profile in docker-compose.yml.
- Vector DB: Chroma DB persisted through mounted vector_db paths.

## 2) Containerization

- backend/Dockerfile: Production image for API + RAG assets.
- frontend/Dockerfile: Nginx image serving UI and proxying /api to backend.
- frontend/nginx/default.conf: Reverse-proxy rules and SPA static fallback.
- docker-compose.yml: Full local stack including observability.
- .dockerignore: Keeps builds reproducible and small.

## 3) CI/CD Pipeline (GitHub Actions)

Workflow file: .github/workflows/ci-cd.yml

Pipeline stages:
1. Lint and unit tests on each push/PR.
2. Integration smoke tests using docker-compose.
3. Build and push backend/frontend images to GHCR.
4. Deploy automatically to staging on main branch.
5. Deploy to production after environment approval.

## 4) Secrets and Environment Variables

- .env.example provides safe template values.
- Never commit real .env values; .gitignore blocks them.
- GitHub Actions repository secrets required:
  - STAGING_SSH_HOST, STAGING_SSH_USER, STAGING_SSH_PRIVATE_KEY, STAGING_APP_DIR
  - PROD_SSH_HOST, PROD_SSH_USER, PROD_SSH_PRIVATE_KEY, PROD_APP_DIR
  - SLACK_WEBHOOK_URL (optional failure notifications)
- Configure GitHub Environments:
  - staging
  - production (set required reviewers for approval gate)

## 5) Deployment and Rollback

- deploy/deploy.sh:
  - Pulls immutable tagged images.
  - Starts backend/frontend with compose deploy overlay.
  - Runs /health check.
  - Auto-rolls back to previous tag on failure.
- deploy/rollback.sh:
  - Manual rollback utility using stored previous tag snapshot.

## 6) Monitoring and Logging

- Prometheus config: monitoring/prometheus/prometheus.yml
- Loki config: monitoring/loki/loki-config.yml
- Promtail config: monitoring/promtail/promtail-config.yml
- Grafana is available via docker-compose on port 3001.

Recommended first dashboards:
- API request rate/latency/error rate from backend metrics.
- Container CPU/memory from cadvisor.
- Backend error logs from Loki.

## 7) Kubernetes Option

Kubernetes manifests are provided under k8s/ for optional orchestration.

- Apply sequence is documented in k8s/README.md.
- Replace placeholder image names and secrets before deployment.

## 8) Local Quick Start (Hackathon)

```bash
cp .env.example .env
docker compose up -d --build
```

Endpoints:
- Frontend: http://localhost:8080
- Backend API: http://localhost:8000
- Swagger: http://localhost:8000/docs
- Prometheus: http://localhost:9090
- Grafana: http://localhost:3001
- Loki: http://localhost:3100

## 9) Remote Host Prerequisites

Target staging/production hosts should have:
- Docker + Docker Compose plugin
- Git
- This repository cloned at STAGING_APP_DIR / PROD_APP_DIR
- .env file configured with runtime secrets

## 10) Hardening Checklist

- Rotate JWT secret and DB passwords.
- Use managed secrets (Vault, AWS/GCP/Azure secret store).
- Enable TLS and WAF on ingress/reverse proxy.
- Add DB backups and restore drills.
- Add SAST/dependency scans in CI.
