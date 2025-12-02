# How to Deploy

This guide provides step-by-step instructions for deploying the DevOps project to different environments.

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Local Development Setup](#local-development-setup)
3. [Development Environment Deployment](#development-environment-deployment)
4. [Staging Environment Deployment](#staging-environment-deployment)
5. [Production Environment Deployment](#production-environment-deployment)
6. [Troubleshooting](#troubleshooting)
7. [Rollback Procedures](#rollback-procedures)

## Prerequisites

### Required Tools

Install the following tools before proceeding:

```bash
# Docker
# Install Docker Desktop or Docker Engine
# https://docs.docker.com/get-docker/

# kubectl
# Install kubectl CLI
# https://kubernetes.io/docs/tasks/tools/

# Terraform
# Install Terraform
# https://www.terraform.io/downloads

# Git
# Install Git
# https://git-scm.com/downloads

# Make (optional)
# Install Make for convenience commands
# https://www.gnu.org/software/make/
```

### Verify Installation

```bash
# Check Docker
docker --version

# Check kubectl
kubectl version --client

# Check Terraform
terraform --version

# Check Git
git --version

# Check Make (optional)
make --version
```

### Access Requirements

Ensure you have access to:
- Git repository with appropriate permissions
- Container registry (GitLab Registry or Docker Hub)
- Kubernetes clusters (development, staging, production)
- ArgoCD instances
- DNS management for your domains

## Local Development Setup

### 1. Clone the Repository

```bash
git clone https://github.com/your-org/devops-project.git
cd devops-project
```

### 2. Set Up Local Infrastructure

```bash
cd terraform/dev

# Initialize Terraform
terraform init

# Plan infrastructure changes
terraform plan

# Apply infrastructure
terraform apply

# Verify K3s cluster
kubectl get nodes
```

### 3. Deploy Local Kubernetes Components

```bash
# Return to project root
cd ../..

# Apply namespace configurations
kubectl apply -f k8s-local/namespace.yaml

# Deploy storage provisioner
kubectl apply -f k8s-local/storage/

# Deploy ingress configurations
kubectl apply -f k8s-local/ingress/

# Deploy monitoring stack
kubectl apply -f k8s-local/monitoring/

# Deploy logging stack
kubectl apply -f k8s-local/logging/
```

### 4. Install ArgoCD

```bash
# Create ArgoCD namespace
kubectl create namespace argocd

# Install ArgoCD
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# Wait for ArgoCD to be ready
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=argocd-server -n argocd --timeout=300s

# Get ArgoCD admin password
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
```

### 5. Apply GitOps Configuration

```bash
# Apply ArgoCD bootstrap configuration
kubectl apply -f gitops/argocd/bootstrap.yaml

# Apply application configurations
kubectl apply -f gitops/argocd/apps/

# Apply platform configurations
kubectl apply -f gitops/argocd/platform/
```

### 6. Access Local Services

Add these entries to your `/etc/hosts` file:

```
127.0.0.1 app.dev.local
127.0.0.1 laravel.dev.local
127.0.0.1 grafana.dev.local
127.0.0.1 prometheus.dev.local
```

Access your services:
- **Application**: http://app.dev.local
- **Laravel API**: http://laravel.dev.local
- **Grafana**: http://grafana.dev.local (admin/admin123)
- **Prometheus**: http://prometheus.dev.local

## Development Environment Deployment

### 1. Configure GitLab CI/CD Variables

In GitLab project settings, configure these variables:

```bash
# Container Registry
CI_REGISTRY_USER=your-registry-username
CI_REGISTRY_PASSWORD=your-registry-password

# Development Kubernetes
KUBE_CONFIG_DEV=base64-encoded-kubeconfig
ARGOCD_SERVER_DEV=https://argocd-dev.example.com
ARGOCD_AUTH_TOKEN_DEV=your-argocd-token

# Environment Variables
APP_URL_DEV=https://app.dev.example.com
API_URL_DEV=https://api.dev.example.com
```

### 2. Development Deployment Process

Development deployments are automatic on push to main branch:

```bash
# Push to main branch
git checkout main
git add .
git commit -m "Deploy to development"
git push origin main
```

### 3. Monitor Deployment

```bash
# Check GitLab CI/CD pipeline
# Navigate to GitLab project → CI/CD → Pipelines

# Check ArgoCD applications
kubectl argocd app list
kubectl argocd app sync development-apps

# Check deployment status
kubectl get deployments -n development
kubectl get pods -n development
kubectl get services -n development
```

### 4. Verify Application

```bash
# Check application logs
kubectl logs -f deployment/nextjs-frontend -n development
kubectl logs -f deployment/laravel-backend -n development

# Test application endpoints
curl https://app.dev.example.com
curl https://api.dev.example.com/api/health

# Check application health
kubectl get ingress -n development
```

## Staging Environment Deployment

### 1. Configure Staging Variables

In GitLab project settings, configure staging variables:

```bash
# Staging Kubernetes
KUBE_CONFIG_STAGING=base64-encoded-kubeconfig
ARGOCD_SERVER_STAGING=https://argocd-staging.example.com
ARGOCD_AUTH_TOKEN_STAGING=your-argocd-token

# Environment Variables
APP_URL_STAGING=https://app.staging.example.com
API_URL_STAGING=https://api.staging.example.com
```

### 2. Create Release Tag

```bash
# Create and push tag
git checkout main
git tag v1.0.0-staging
git push origin v1.0.0-staging
```

### 3. Manual Deployment Trigger

1. Navigate to GitLab project → CI/CD → Pipelines
2. Find the pipeline for your tag
3. Click "Play" on the staging deployment job
4. Confirm the deployment

### 4. Monitor Staging Deployment

```bash
# Check deployment progress
kubectl get deployments -n staging
kubectl get pods -n staging

# Check blue-green deployment status
kubectl get ingress -n staging
kubectl get services -n staging

# Monitor application logs
kubectl logs -f deployment/nextjs-frontend -n staging
kubectl logs -f deployment/laravel-backend -n staging
```

### 5. Staging Testing

```bash
# Run integration tests
curl https://app.staging.example.com
curl https://api.staging.example.com/api/health

# Test application functionality
# Navigate to staging application URL
# Test all major features

# Check monitoring dashboards
# Navigate to Grafana staging dashboard
# Verify all metrics are healthy
```

## Production Environment Deployment

### 1. Configure Production Variables

In GitLab project settings, configure production variables:

```bash
# Production Kubernetes
KUBE_CONFIG_PROD=base64-encoded-kubeconfig
ARGOCD_SERVER_PROD=https://argocd-prod.example.com
ARGOCD_AUTH_TOKEN_PROD=your-argocd-token

# Environment Variables
APP_URL_PROD=https://app.example.com
API_URL_PROD=https://api.example.com

# Production-specific settings
PRODUCTION_APPROVAL_REQUIRED=true
BLUE_GREEN_DEPLOYMENT=true
AUTO_SCALING_ENABLED=true
```

### 2. Create Production Release Tag

```bash
# Create and push tag
git checkout main
git tag v1.0.0
git push origin v1.0.0
```

### 3. Production Approval Process

1. Navigate to GitLab project → CI/CD → Pipelines
2. Find the pipeline for your tag
3. Click "Play" on the production deployment job
4. **Wait for approval** (requires manual approval)
5. **Production team approves** the deployment
6. Deployment proceeds automatically

### 4. Monitor Production Deployment

```bash
# Check deployment status
kubectl get deployments -n production
kubectl get pods -n production

# Monitor blue-green deployment
kubectl get ingress -n production
kubectl get services -n production

# Check application health
kubectl logs -f deployment/nextjs-frontend -n production
kubectl logs -f deployment/laravel-backend -n production

# Monitor application metrics
# Navigate to Grafana production dashboard
# Check response times, error rates, resource usage
```

### 5. Production Verification

```bash
# Test application endpoints
curl https://app.example.com
curl https://api.example.com/api/health

# Check SSL certificates
openssl s_client -connect app.example.com:443 -showcerts

# Verify DNS resolution
nslookup app.example.com
nslookup api.example.com

# Test application functionality
# Navigate to production application
# Test critical user journeys
# Verify payment processing
# Check user authentication
```

## Troubleshooting

### Common Issues

#### 1. Deployment Fails

```bash
# Check deployment events
kubectl describe deployment nextjs-frontend -n development
kubectl describe deployment laravel-backend -n development

# Check pod events
kubectl describe pod -n development

# Check logs
kubectl logs deployment/nextjs-frontend -n development
kubectl logs deployment/laravel-backend -n development
```

#### 2. Application Not Accessible

```bash
# Check ingress status
kubectl get ingress -n development
kubectl describe ingress -n development

# Check service status
kubectl get services -n development
kubectl describe service nextjs-frontend -n development

# Check DNS resolution
nslookup app.dev.local
nslookup laravel.dev.local
```

#### 3. Certificate Issues

```bash
# Check certificate status
kubectl get certificates -n development
kubectl describe certificate -n development

# Check cert-manager logs
kubectl logs -n cert-manager deployment/cert-manager

# Check certificate requests
kubectl get certificaterequests -n development
```

#### 4. Database Connection Issues

```bash
# Check database deployment
kubectl get deployment postgres -n development
kubectl logs deployment/postgres -n development

# Check database service
kubectl get service postgres -n development
kubectl describe service postgres -n development

# Test database connection
kubectl exec -it deployment/laravel-backend -n development -- php artisan migrate:status
```

### Getting Help

If you encounter issues:

1. **Check logs**: Always check application and infrastructure logs
2. **Check events**: Look for Kubernetes events
3. **Check documentation**: Refer to troubleshooting guides
4. **Check monitoring**: Look at Grafana dashboards
5. **Contact team**: Reach out to DevOps team for assistance

## Rollback Procedures

### Development Rollback

```bash
# Rollback deployment
kubectl rollout undo deployment/nextjs-frontend -n development
kubectl rollout undo deployment/laravel-backend -n development

# Check rollback status
kubectl rollout status deployment/nextjs-frontend -n development
kubectl rollout status deployment/laravel-backend -n development
```

### Staging Rollback

```bash
# Rollback staging deployment
kubectl rollout undo deployment/nextjs-frontend -n staging
kubectl rollout undo deployment/laravel-backend -n staging

# Check rollback status
kubectl rollout status deployment/nextjs-frontend -n staging
kubectl rollout status deployment/laravel-backend -n staging
```

### Production Rollback

```bash
# Emergency rollback (use with caution)
kubectl rollout undo deployment/nextjs-frontend -n production
kubectl rollout undo deployment/laravel-backend -n production

# Check rollback status
kubectl rollout status deployment/nextjs-frontend -n production
kubectl rollout status deployment/laravel-backend -n production

# Verify application health
kubectl get pods -n production
kubectl logs deployment/nextjs-frontend -n production
```

### Blue-Green Rollback

For blue-green deployments:

```bash
# Switch traffic back to previous version
kubectl patch service nextjs-frontend -n production -p '{"spec":{"selector":{"version":"previous"}}}'
kubectl patch service laravel-backend -n production -p '{"spec":{"selector":{"version":"previous"}}}'

# Verify traffic routing
kubectl get services -n production
kubectl describe service nextjs-frontend -n production
```

## Best Practices

### Pre-Deployment Checklist

- [ ] All tests pass in CI/CD pipeline
- [ ] Security scans show no critical vulnerabilities
- [ ] Database migrations are tested
- [ ] Configuration is validated
- [ ] Monitoring dashboards are set up
- [ ] Rollback plan is prepared

### Post-Deployment Checklist

- [ ] Application is accessible and functional
- [ ] All health checks pass
- [ ] Monitoring shows healthy metrics
- [ ] Logs show no errors
- [ ] SSL certificates are valid
- [ ] DNS resolution works correctly

### Deployment Communication

- **Pre-deployment**: Notify team of upcoming deployment
- **During deployment**: Monitor and communicate status
- **Post-deployment**: Confirm successful deployment
- **Issues**: Immediately communicate any problems

This deployment guide ensures consistent, reliable, and secure application deployments across all environments.