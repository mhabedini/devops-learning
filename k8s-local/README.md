# Local Kubernetes Configuration

This directory contains local-only Kubernetes configurations that are not managed by GitOps.

## Structure

```
k8s-local/
├── namespace.yaml              # Core namespaces
├── storage/                    # Storage configurations
│   └── local-path-provisioner.yaml
├── ingress/                    # Ingress configurations
│   └── local-ingress.yaml
├── cert-manager/               # Certificate management
├── monitoring/                 # Monitoring stack
│   ├── prometheus.yaml
│   └── grafana.yaml
└── logging/                    # Logging stack
    ├── loki.yaml
    └── promtail.yaml
```

## Components

### Namespaces
Core namespaces for organizing resources:
- `development` - Development environment
- `staging` - Staging environment
- `production` - Production environment
- `monitoring` - Monitoring tools
- `logging` - Logging stack
- `ingress-nginx` - Ingress controller
- `cert-manager` - Certificate management
- `argocd` - GitOps management

### Storage
Local Path Provisioner for dynamic volume provisioning:
- Automatically creates PersistentVolumes
- Uses local node storage
- Suitable for development environments

### Ingress
Local ingress configuration:
- Routes traffic to applications
- Basic authentication for monitoring tools
- SSL termination (when certificates are available)

### Monitoring
Prometheus and Grafana stack:
- Prometheus for metrics collection
- Grafana for visualization
- Pre-configured data sources
- Basic dashboards

### Logging
Loki and Promtail stack:
- Loki for log aggregation
- Promtail for log collection
- Integrated with Grafana

## Deployment

Deploy all local configurations:

```bash
# Apply all configurations
kubectl apply -f k8s-local/

# Or apply individually
kubectl apply -f k8s-local/namespace.yaml
kubectl apply -f k8s-local/storage/
kubectl apply -f k8s-local/ingress/
kubectl apply -f k8s-local/monitoring/
kubectl apply -f k8s-local/logging/
```

## Accessing Services

After deployment, you can access:

- **Grafana**: http://grafana.dev.local (admin/admin123)
- **Prometheus**: http://prometheus.dev.local
- **Application**: http://app.dev.local
- **Laravel API**: http://laravel.dev.local

## Local Development Setup

1. **Install K3s cluster**:
   ```bash
   cd terraform/dev
   terraform init
   terraform apply
   ```

2. **Apply local configurations**:
   ```bash
   kubectl apply -f k8s-local/
   ```

3. **Install ArgoCD**:
   ```bash
   kubectl create namespace argocd
   kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
   ```

4. **Apply GitOps configurations**:
   ```bash
   kubectl apply -f gitops/argocd/
   ```

## Notes

- These configurations are for local development only
- Not managed by GitOps/ArgoCD
- Should be applied manually when setting up local environment
- Storage uses local node storage (not suitable for production)
- Basic authentication credentials are hardcoded (change for production)