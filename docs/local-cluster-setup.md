# Local Cluster Setup

This guide provides detailed instructions for setting up a local Kubernetes cluster using K3s for development purposes.

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [K3s Installation](#k3s-installation)
3. [Cluster Configuration](#cluster-configuration)
4. [Local Storage Setup](#local-storage-setup)
5. [Ingress Controller Setup](#ingress-controller-setup)
6. [Monitoring Setup](#monitoring-setup)
7. [Logging Setup](#logging-setup)
8. [ArgoCD Installation](#argocd-installation)
9. [Local Development Workflow](#local-development-workflow)
10. [Troubleshooting](#troubleshooting)

## Prerequisites

### System Requirements

- **Operating System**: Linux, macOS, or Windows (WSL2 recommended)
- **CPU**: 2 cores minimum, 4 cores recommended
- **Memory**: 4GB minimum, 8GB recommended
- **Storage**: 20GB minimum free space
- **Network**: Internet connection for downloading images

### Required Tools

Install these tools before proceeding:

```bash
# Install kubectl
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl

# Verify installation
kubectl version --client
```

## K3s Installation

### Quick Installation

```bash
# Install K3s with default settings
curl -sfL https://get.k3s.io | sh -

# Check K3s status
sudo systemctl status k3s

# Verify cluster is running
kubectl get nodes
```

### Custom Installation

For development with custom configuration:

```bash
# Install K3s with custom options
curl -sfL https://get.k3s.io | sh -s - \
  --disable traefik \
  --disable servicelb \
  --write-kubeconfig-mode 644 \
  --cluster-cidr 10.42.0.0/16 \
  --service-cidr 10.43.0.0/16 \
  --cluster-dns 10.43.0.10 \
  --cluster-domain cluster.local \
  --node-label node-role.kubernetes.io/master=true

# Check installation
kubectl get nodes -o wide
```

### K3s Configuration Options

```bash
# Common K3s installation options:
--disable traefik          # Disable default Traefik ingress
--disable servicelb        # Disable default load balancer
--write-kubeconfig-mode 644 # Make kubeconfig readable
--cluster-cidr             # Pod network CIDR
--service-cidr             # Service network CIDR
--cluster-dns              # Cluster DNS IP
--cluster-domain           # Cluster domain
--node-label               # Node labels
--tls-san                  # Additional TLS SANs
```

## Cluster Configuration

### Kubeconfig Setup

```bash
# Copy K3s kubeconfig to default location
cp /etc/rancher/k3s/k3s.yaml ~/.kube/config

# Or set KUBECONFIG environment variable
export KUBECONFIG=/etc/rancher/k3s/k3s.yaml

# Make it permanent
echo 'export KUBECONFIG=/etc/rancher/k3s/k3s.yaml' >> ~/.bashrc
```

### Node Configuration

```bash
# Label nodes for specific roles
kubectl label node $(kubectl get nodes -o jsonpath='{.items[0].metadata.name}') node-role.kubernetes.io/worker=true
kubectl label node $(kubectl get nodes -o jsonpath='{.items[0].metadata.name}') node-role.kubernetes.io/ingress=true

# Add taints for node affinity
kubectl taint node $(kubectl get nodes -o jsonpath='{.items[0].metadata.name}') dedicated=ingress:NoSchedule

# Verify node labels and taints
kubectl get nodes --show-labels
kubectl describe node $(kubectl get nodes -o jsonpath='{.items[0].metadata.name}')
```

### Resource Limits

```bash
# Configure resource limits for K3s
echo 'K3S_EXEC="--kubelet-arg=eviction-hard=imagefs.available<1%,nodefs.available<1% \
  --kubelet-arg=eviction-minimum-reclaim=imagefs.available=1%,nodefs.available=1%"' | sudo tee /etc/systemd/system/k3s.service.env

# Restart K3s to apply changes
sudo systemctl daemon-reload
sudo systemctl restart k3s
```

## Local Storage Setup

### Local Path Provisioner

```bash
# Apply local path provisioner
kubectl apply -f k8s-local/storage/local-path-provisioner.yaml

# Verify storage class
kubectl get storageclass
kubectl get sc

# Test storage provisioning
kubectl apply -f - <<EOF
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: test-pvc
  namespace: default
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 1Gi
  storageClassName: local-path
EOF

# Check PVC status
kubectl get pvc test-pvc
```

### Storage Configuration

```bash
# Configure local path provisioner storage directory
sudo mkdir -p /opt/local-path-provisioner
sudo chmod 777 /opt/local-path-provisioner

# Verify local storage path
ls -la /opt/local-path-provisioner/
```

## Ingress Controller Setup

### Nginx Ingress Controller

```bash
# Install Nginx Ingress Controller
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.8.1/deploy/static/provider/cloud/deploy.yaml

# Wait for ingress controller to be ready
kubectl wait --namespace ingress-nginx \
  --for=condition=ready pod \
  --selector=app.kubernetes.io/component=controller \
  --timeout=120s

# Verify ingress controller
kubectl get pods -n ingress-nginx
kubectl get services -n ingress-nginx
```

### Local Ingress Configuration

```bash
# Apply local ingress configuration
kubectl apply -f k8s-local/ingress/local-ingress.yaml

# Verify ingress resources
kubectl get ingress -A
kubectl describe ingress -A
```

### DNS Configuration

Add these entries to your `/etc/hosts` file:

```
127.0.0.1 app.dev.local
127.0.0.1 laravel.dev.local
127.0.0.1 grafana.dev.local
127.0.0.1 prometheus.dev.local
127.0.0.1 loki.dev.local
```

## Monitoring Setup

### Prometheus Installation

```bash
# Apply Prometheus configuration
kubectl apply -f k8s-local/monitoring/prometheus.yaml

# Verify Prometheus deployment
kubectl get deployment prometheus -n monitoring
kubectl get service prometheus-server -n monitoring

# Check Prometheus logs
kubectl logs -f deployment/prometheus -n monitoring
```

### Grafana Installation

```bash
# Apply Grafana configuration
kubectl apply -f k8s-local/monitoring/grafana.yaml

# Verify Grafana deployment
kubectl get deployment grafana -n monitoring
kubectl get service grafana -n monitoring

# Get Grafana admin password
kubectl get secret grafana-admin -n monitoring -o jsonpath='{.data.admin-password}' | base64 -d
```

### Monitoring Verification

```bash
# Access Prometheus
kubectl port-forward service/prometheus-server 9090:9090 -n monitoring
# Visit http://localhost:9090

# Access Grafana
kubectl port-forward service/grafana 3000:3000 -n monitoring
# Visit http://localhost:3000 (admin/admin123)
```

## Logging Setup

### Loki Installation

```bash
# Apply Loki configuration
kubectl apply -f k8s-local/logging/loki.yaml

# Verify Loki deployment
kubectl get deployment loki -n logging
kubectl get service loki -n logging

# Check Loki logs
kubectl logs -f deployment/loki -n logging
```

### Promtail Installation

```bash
# Apply Promtail configuration
kubectl apply -f k8s-local/logging/promtail.yaml

# Verify Promtail daemonset
kubectl get daemonset promtail -n logging
kubectl get pods -n logging

# Check Promtail logs
kubectl logs -f daemonset/promtail -n logging
```

### Logging Verification

```bash
# Access Loki
kubectl port-forward service/loki 3100:3100 -n logging
# Visit http://localhost:3100/ready

# Test log collection
kubectl logs -f daemonset/promtail -n logging | grep "entry"
```

## ArgoCD Installation

### ArgoCD Server Installation

```bash
# Create ArgoCD namespace
kubectl create namespace argocd

# Install ArgoCD
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# Wait for ArgoCD to be ready
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=argocd-server -n argocd --timeout=300s

# Verify ArgoCD installation
kubectl get pods -n argogcd
kubectl get services -n argocd
```

### ArgoCD CLI Installation

```bash
# Install ArgoCD CLI
curl -sSL -o argocd-linux-amd64 https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-amd64
sudo install -m 555 argocd-linux-amd64 /usr/local/bin/argocd
rm argocd-linux-amd64

# Verify installation
argocd version --client
```

### ArgoCD Configuration

```bash
# Port forward to ArgoCD server
kubectl port-forward service/argocd-server 8080:443 -n argocd

# Get ArgoCD admin password
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d

# Login to ArgoCD
argocd login localhost:8080 --insecure

# Change admin password
argocd account update-password
```

### GitOps Configuration

```bash
# Apply GitOps bootstrap configuration
kubectl apply -f gitops/argocd/bootstrap.yaml

# Verify ArgoCD applications
argocd app list
argocd app get development-apps
argocd app get staging-apps
argocd app get production-apps
```

## Local Development Workflow

### 1. Start Local Cluster

```bash
# Start K3s (if not running)
sudo systemctl start k3s

# Verify cluster status
kubectl get nodes
kubectl get namespaces
```

### 2. Deploy Local Infrastructure

```bash
# Apply all local configurations
kubectl apply -f k8s-local/

# Or apply individually
kubectl apply -f k8s-local/namespace.yaml
kubectl apply -f k8s-local/storage/
kubectl apply -f k8s-local/ingress/
kubectl apply -f k8s-local/monitoring/
kubectl apply -f k8s-local/logging/
```

### 3. Deploy Applications

```bash
# Apply GitOps applications
kubectl apply -f gitops/argocd/

# Check application status
argocd app list
kubectl get pods -A
```

### 4. Access Applications

```bash
# Port forward to applications
kubectl port-forward service/nextjs-frontend 3000:3000 -n development
kubectl port-forward service/laravel-backend 8080:80 -n development

# Access monitoring tools
kubectl port-forward service/grafana 3000:3000 -n monitoring
kubectl port-forward service/prometheus-server 9090:9090 -n monitoring
```

### 5. Development Workflow

```bash
# Make code changes
# Build Docker images locally
docker build -t nextjs-frontend:dev apps/nextjs-frontend/
docker build -t laravel-backend:dev apps/laravel-backend/

# Deploy to local cluster
kubectl apply -f gitops/apps/development/

# Test changes
# Access application at http://localhost:3000
# Access API at http://localhost:8080
```

## Troubleshooting

### K3s Issues

```bash
# Check K3s service status
sudo systemctl status k3s

# View K3s logs
sudo journalctl -u k3s -f

# Restart K3s
sudo systemctl restart k3s

# Reset K3s (WARNING: This will delete all data)
sudo systemctl stop k3s
sudo rm -rf /etc/rancher/k3s/
sudo rm -rf /var/lib/rancher/k3s/
sudo systemctl start k3s
```

### Ingress Issues

```bash
# Check ingress controller logs
kubectl logs -n ingress-nginx deployment/ingress-nginx-controller

# Check ingress resources
kubectl get ingress -A
kubectl describe ingress <ingress-name> -n <namespace>

# Test ingress connectivity
curl -H "Host: app.dev.local" http://localhost
```

### Storage Issues

```bash
# Check storage classes
kubectl get storageclass

# Check PVC status
kubectl get pvc -A
kubectl describe pvc <pvc-name> -n <namespace>

# Check local path provisioner logs
kubectl logs -n local-storage deployment/local-path-provisioner
```

### ArgoCD Issues

```bash
# Check ArgoCD server logs
kubectl logs -n argocd deployment/argocd-server

# Check ArgoCD application controller logs
kubectl logs -n argocd deployment/argocd-application-controller

# Check ArgoCD repo server logs
kubectl logs -n argocd deployment/argocd-repo-server

# Reset ArgoCD admin password
kubectl -n argocd patch secret argocd-secret -p '{"data": {"admin.password": null}}'
kubectl -n argocd delete pod -l app.kubernetes.io/name=argocd-server
```

### Resource Issues

```bash
# Check resource usage
kubectl top nodes
kubectl top pods -A

# Check resource quotas
kubectl get resourcequotas -A

# Check pod resource requests and limits
kubectl get pods -A -o custom-columns=NAME:.metadata.name,NAMESPACE:.metadata.namespace,CPU_REQUEST:.spec.containers[0].resources.requests.cpu,CPU_LIMIT:.spec.containers[0].resources.limits.cpu,MEMORY_REQUEST:.spec.containers[0].resources.requests.memory,MEMORY_LIMIT:.spec.containers[0].resources.limits.memory
```

### Network Issues

```bash
# Check network policies
kubectl get networkpolicies -A

# Check service endpoints
kubectl get endpoints -A

# Test DNS resolution
kubectl exec -it <pod-name> -- nslookup kubernetes.default

# Check network connectivity
kubectl exec -it <pod-name> -- ping <service-name>
```

## Performance Optimization

### Resource Limits

```bash
# Set resource requests and limits for pods
kubectl patch deployment <deployment-name> -n <namespace> -p '{"spec":{"template":{"spec":{"containers":[{"name":"<container-name>","resources":{"requests":{"cpu":"100m","memory":"128Mi"},"limits":{"cpu":"500m","memory":"512Mi"}}}]}}}}'
```

### Node Affinity

```bash
# Configure node affinity for pods
kubectl patch deployment <deployment-name> -n <namespace> -p '{"spec":{"template":{"spec":{"affinity":{"nodeAffinity":{"requiredDuringSchedulingIgnoredDuringExecution":{"nodeSelectorTerms":[{"matchExpressions":[{"key":"node-role.kubernetes.io/worker","operator":"In","values":["true"]}]}]}}}}}}}}'
```

### Pod Disruption Budgets

```bash
# Create pod disruption budget
kubectl apply -f - <<EOF
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: <pdb-name>
  namespace: <namespace>
spec:
  minAvailable: 1
  selector:
    matchLabels:
      app: <app-label>
EOF
```

## Cleanup

### Remove Local Cluster

```bash
# Uninstall K3s
sudo systemctl stop k3s
sudo systemctl disable k3s
sudo rm -rf /etc/rancher/k3s/
sudo rm -rf /var/lib/rancher/k3s/
sudo rm -rf /usr/local/bin/k3s*
sudo rm -rf /etc/systemd/system/k3s.service
sudo rm -rf ~/.kube/k3s.yaml
```

### Remove Local Data

```bash
# Remove local storage data
sudo rm -rf /opt/local-path-provisioner/

# Remove Docker images
docker system prune -a

# Remove K3s containers
sudo docker ps -a | grep k3s | awk '{print $1}' | xargs sudo docker rm -f
```

This local cluster setup provides a complete development environment that closely mirrors production Kubernetes deployments while being lightweight and easy to manage.