# Kubernetes Deployment Notes

This folder contains a minimal Kubernetes deployment option for hackathon/demo usage.

## Files

- namespace.yaml: Namespace for isolating all SAR resources.
- configmap.yaml: Non-sensitive runtime configuration.
- secret.example.yaml: Secret template (replace values before apply).
- postgres.yaml: PostgreSQL deployment + PVC + Service.
- backend.yaml: FastAPI backend deployment + Service.
- frontend.yaml: Nginx frontend deployment + Service.
- ingress.yaml: Ingress routes `/api` to backend and everything else to frontend.

## Apply Order

```bash
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/secret.example.yaml
kubectl apply -f k8s/postgres.yaml
kubectl apply -f k8s/backend.yaml
kubectl apply -f k8s/frontend.yaml
kubectl apply -f k8s/ingress.yaml
```

## Production Notes

- Use sealed secrets or an external secrets operator instead of raw Kubernetes secrets.
- Replace image tags with immutable SHA tags from CI/CD.
- Enable TLS on ingress (cert-manager) before internet exposure.
- Prefer managed PostgreSQL for production resilience.
