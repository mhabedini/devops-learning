# DevOps Project

A comprehensive DevOps project template with GitOps, CI/CD, monitoring, and local development setup.

## 🚀 Features

- **Infrastructure as Code**: Terraform modules for K3s cluster, Docker, and VM provisioning
- **GitOps**: ArgoCD-managed Kubernetes deployments with automated sync
- **CI/CD**: GitLab CI/CD pipeline with multi-stage builds, testing, and deployment
- **Containerization**: Docker configurations for Laravel, Next.js, Redis, Meilisearch, and PostgreSQL
- **Monitoring**: Prometheus and Grafana stack for metrics and visualization
- **Logging**: Loki and Promtail for centralized log aggregation
- **Security**: Automated security scanning, secret detection, and compliance checks
- **Local Development**: Complete local development environment with K3s cluster

## 📁 Project Structure

```
devops-project/
├── terraform/              # Infrastructure as Code
│   ├── modules/           # Reusable Terraform modules
│   ├── dev/               # Development environment
│   └── README.md
├── gitops/                # GitOps-managed configurations
│   ├── apps/             # Application deployments
│   ├── platform/         # Platform infrastructure
│   └── argocd/           # ArgoCD configuration
├── docker/                # Docker configurations
│   ├── laravel/          # Laravel backend
│   ├── nextjs/           # Next.js frontend
│   ├── redis/            # Redis cache
│   ├── meilisearch/      # Search engine
│   └── postgres/         # PostgreSQL database
├── gitlab-ci/             # CI/CD pipeline configuration
│   ├── templates/        # Reusable pipeline templates
│   └── env/              # Environment variables
├── k8s-local/             # Local Kubernetes configurations
│   ├── storage/          # Storage classes
│   ├── ingress/          # Ingress configurations
│   ├── monitoring/       # Monitoring stack
│   └── logging/          # Logging stack
├── apps/                  # Application source code (optional)
│   ├── laravel-backend/  # Laravel backend
│   └── nextjs-frontend/  # Next.js frontend
└── docs/                  # Documentation
```

## 🛠️ Quick Start

### Prerequisites

- Docker Desktop or Docker Engine
- kubectl CLI
- Terraform
- Git
- Make (optional, for convenience commands)

### 1. Clone the Repository

```bash
git clone https://github.com/your-org/devops-project.git
cd devops-project
```

### 2. Set Up Local Infrastructure

```bash
cd terraform/dev
terraform init
terraform plan
terraform apply
```

### 3. Deploy Local Kubernetes Components

```bash
kubectl apply -f k8s-local/
```

### 4. Install ArgoCD

```bash
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
```

### 5. Apply GitOps Configuration

```bash
kubectl apply -f gitops/argocd/
```

### 6. Access Your Applications

- **Application**: http://app.dev.local
- **Laravel API**: http://laravel.dev.local
- **Grafana**: http://grafana.dev.local (admin/admin123)
- **Prometheus**: http://prometheus.dev.local

## 🔧 Configuration

### Environment Variables

Environment-specific variables are configured in:
- `gitlab-ci/env/dev.env` - Development environment
- `gitlab-ci/env/staging.env` - Staging environment
- `gitlab-ci/env/prod.env` - Production environment

### GitLab CI/CD Variables

Configure these in your GitLab project settings:

- `CI_REGISTRY_USER` - Docker registry username
- `CI_REGISTRY_PASSWORD` - Docker registry password
- `KUBE_CONFIG_DEV` - Development Kubernetes config
- `KUBE_CONFIG_STAGING` - Staging Kubernetes config
- `KUBE_CONFIG_PROD` - Production Kubernetes config
- `ARGOCD_SERVER_*` - ArgoCD server URLs
- `ARGOCD_AUTH_TOKEN_*` - ArgoCD authentication tokens

## 📊 Monitoring

The project includes a complete monitoring stack:

- **Prometheus**: Metrics collection and alerting
- **Grafana**: Visualization and dashboards
- **Loki**: Log aggregation
- **Promtail**: Log collection from pods

Access monitoring tools:
- Grafana: http://grafana.dev.local
- Prometheus: http://prometheus.dev.local

## 🔒 Security

Security features include:

- **Container Scanning**: Trivy for vulnerability detection
- **Dependency Scanning**: Semgrep for dependency vulnerabilities
- **Secret Detection**: TruffleHog for exposed secrets
- **Infrastructure Scanning**: Checkov for IaC security
- **SAST/DAST**: SonarQube and OWASP ZAP for application security
- **License Compliance**: FOSSA for license compliance

## 🚀 Deployment

### Development Environment

Automatic deployment on push to main branch:

```bash
git push origin main
```

### Staging Environment

Manual deployment on tag creation:

```bash
git tag v1.0.0
git push origin v1.0.0
# Then manually trigger deployment in GitLab CI/CD
```

### Production Environment

Manual deployment on tag creation with approval:

```bash
git tag v1.0.0
git push origin v1.0.0
# Then manually approve deployment in GitLab CI/CD
```

## 🧪 Testing

Run tests locally:

```bash
# Laravel tests
cd apps/laravel-backend
composer test

# Next.js tests
cd apps/nextjs-frontend
npm test
```

## 📚 Documentation

Detailed documentation is available in the `docs/` directory:

- [Architecture Overview](docs/architecture.md)
- [Deployment Guide](docs/how-to-deploy.md)
- [Kubernetes Cheatsheet](docs/kubernetes-cheatsheet.md)
- [Local Cluster Setup](docs/local-cluster-setup.md)
- [Troubleshooting](docs/troubleshooting.md)
- [Glossary](docs/glossary.md)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/amazing-feature`
3. Commit your changes: `git commit -m 'Add amazing feature'`
4. Push to the branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [K3s](https://k3s.io/) - Lightweight Kubernetes
- [ArgoCD](https://argoproj.github.io/cd/) - GitOps continuous delivery
- [Terraform](https://www.terraform.io/) - Infrastructure as Code
- [GitLab](https://about.gitlab.com/) - DevOps platform
- [Prometheus](https://prometheus.io/) - Monitoring and alerting
- [Grafana](https://grafana.com/) - Visualization and dashboards
- [Loki](https://grafana.com/oss/loki/) - Log aggregation
- [Nginx Ingress](https://kubernetes.github.io/ingress-nginx/) - Ingress controller
- [Cert-Manager](https://cert-manager.io/) - Certificate management