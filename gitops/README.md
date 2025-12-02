# GitOps Configuration

This directory contains all GitOps-managed configurations for the platform and applications.

## Structure

```
gitops/
├── apps/              # Application configurations
│   ├── laravel/       # Laravel backend application
│   ├── nextjs/        # Next.js frontend application
│   ├── redis/         # Redis cache
│   ├── meilisearch/   # Search engine
│   └── postgres/      # PostgreSQL database
├── platform/          # Platform infrastructure
│   ├── nginx-ingress/ # Ingress controller
│   ├── cert-manager/  # Certificate management
│   ├── sops-operator/ # Secrets management
│   ├── prometheus/    # Monitoring
│   ├── grafana/       # Dashboards
│   ├── elk/           # Logging stack
│   └── storage/       # Storage classes
└── argocd/           # ArgoCD configuration
    ├── bootstrap.yaml # Bootstrap applications
    └── projects.yaml  # ArgoCD projects
```

## Applications

### Laravel
- PHP backend application
- Includes PostgreSQL and Redis dependencies
- Auto-scaling enabled
- Health checks configured

### Next.js
- React frontend application
- Server-side rendering (SSR)
- API integration with Laravel backend
- Auto-scaling enabled

## Platform Components

### nginx-ingress
- Ingress controller for routing
- LoadBalancer service type
- SSL termination
- Rate limiting and security headers

### cert-manager
- Automated certificate management
- Let's Encrypt integration
- Wildcard certificate support
- Automatic renewal

### Monitoring Stack
- Prometheus for metrics collection
- Grafana for visualization
- Service discovery enabled
- Custom dashboards

## Deployment

All configurations are automatically deployed by ArgoCD when changes are pushed to the repository.

**Manual sync (if needed):**
```bash
kubectl apply -f gitops/argocd/bootstrap.yaml
```