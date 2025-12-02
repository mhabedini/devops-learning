# Kubernetes Cheatsheet

A comprehensive reference guide for common Kubernetes operations used in this project.

## Table of Contents

1. [Basic Commands](#basic-commands)
2. [Resource Management](#resource-management)
3. [Pod Operations](#pod-operations)
4. [Service Operations](#service-operations)
5. [Ingress Operations](#ingress-operations)
6. [ConfigMap and Secret Operations](#configmap-and-secret-operations)
7. [Deployment Operations](#deployment-operations)
8. [Namespace Operations](#namespace-operations)
9. [Storage Operations](#storage-operations)
10. [Monitoring and Debugging](#monitoring-and-debugging)
11. [ArgoCD Operations](#argocd-operations)
12. [Helm Operations](#helm-operations)
13. [Security Operations](#security-operations)
14. [Useful Aliases](#useful-aliases)

## Basic Commands

### Cluster Information

```bash
# Show cluster information
kubectl cluster-info

# Show cluster nodes
kubectl get nodes
kubectl get nodes -o wide

# Show node details
kubectl describe node <node-name>

# Show cluster events
kubectl get events --sort-by=.metadata.creationTimestamp
```

### Context and Configuration

```bash
# Show current context
kubectl config current-context

# List all contexts
kubectl config get-contexts

# Switch context
kubectl config use-context <context-name>

# Set namespace for current context
kubectl config set-context --current --namespace=<namespace>
```

## Resource Management

### Get Resources

```bash
# Get all resources in current namespace
kubectl get all

# Get resources in all namespaces
kubectl get all --all-namespaces

# Get specific resource types
kubectl get pods
kubectl get services
kubectl get deployments
kubectl get ingress
kubectl get configmaps
kubectl get secrets
kubectl get pv,pvc

# Get resources with labels
kubectl get pods -l app=nextjs-frontend
kubectl get services -l environment=development

# Get resources in specific namespace
kubectl get pods -n development
kubectl get services -n production
```

### Describe Resources

```bash
# Describe a pod
kubectl describe pod <pod-name>
kubectl describe pod <pod-name> -n <namespace>

# Describe a service
kubectl describe service <service-name>

# Describe a deployment
kubectl describe deployment <deployment-name>

# Describe an ingress
kubectl describe ingress <ingress-name>
```

### Delete Resources

```bash
# Delete a pod
kubectl delete pod <pod-name>

# Delete a service
kubectl delete service <service-name>

# Delete a deployment
kubectl delete deployment <deployment-name>

# Delete resources by label
kubectl delete pods -l app=nextjs-frontend

# Delete all resources in namespace
kubectl delete all --all -n <namespace>
```

## Pod Operations

### Pod Logs

```bash
# Get pod logs
kubectl logs <pod-name>

# Get pod logs from specific container
kubectl logs <pod-name> -c <container-name>

# Follow pod logs (tail -f)
kubectl logs -f <pod-name>

# Get previous container logs
kubectl logs <pod-name> --previous

# Get logs from all containers in pod
kubectl logs <pod-name> --all-containers=true

# Get logs from deployment
kubectl logs deployment/<deployment-name>

# Get logs from specific namespace
kubectl logs <pod-name> -n <namespace>
```

### Pod Execution

```bash
# Execute command in pod
kubectl exec <pod-name> -- <command>

# Execute command in specific container
kubectl exec <pod-name> -c <container-name> -- <command>

# Get interactive shell
kubectl exec -it <pod-name> -- /bin/bash
kubectl exec -it <pod-name> -- /bin/sh

# Execute command in deployment
kubectl exec deployment/<deployment-name> -- <command>

# Copy files to/from pod
kubectl cp <local-file> <pod-name>:<remote-path>
kubectl cp <pod-name>:<remote-path> <local-file>
```

### Pod Debugging

```bash
# Port forward to pod
kubectl port-forward <pod-name> <local-port>:<pod-port>

# Port forward to deployment
kubectl port-forward deployment/<deployment-name> <local-port>:<pod-port>

# Port forward to service
kubectl port-forward service/<service-name> <local-port>:<service-port>

# Get pod YAML
kubectl get pod <pod-name> -o yaml

# Get pod events
kubectl get events --field-selector involvedObject.name=<pod-name>
```

## Service Operations

### Service Management

```bash
# Get services
kubectl get services
kubectl get services -n <namespace>

# Describe service
kubectl describe service <service-name>

# Get service endpoints
kubectl get endpoints <service-name>

# Port forward to service
kubectl port-forward service/<service-name> <local-port>:<service-port>
```

### Service Types

```bash
# Get service types
kubectl get services -o custom-columns=NAME:.metadata.name,TYPE:.spec.type,CLUSTER-IP:.spec.clusterIP,EXTERNAL-IP:.spec.externalIP

# Get load balancer services
kubectl get services --field-selector spec.type=LoadBalancer

# Get node port services
kubectl get services --field-selector spec.type=NodePort
```

## Ingress Operations

### Ingress Management

```bash
# Get ingress resources
kubectl get ingress
kubectl get ingress -n <namespace>

# Describe ingress
kubectl describe ingress <ingress-name>

# Get ingress IP/hostname
kubectl get ingress <ingress-name> -o jsonpath='{.status.loadBalancer.ingress[0].ip}'
kubectl get ingress <ingress-name> -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'

# Get ingress rules
kubectl get ingress <ingress-name> -o jsonpath='{.spec.rules[0].host}'
```

### Ingress Debugging

```bash
# Check ingress controller logs
kubectl logs -n ingress-nginx deployment/ingress-nginx-controller

# Check ingress events
kubectl describe ingress <ingress-name>

# Test ingress connectivity
curl -H "Host: <ingress-host>" <ingress-ip>
```

## ConfigMap and Secret Operations

### ConfigMap Operations

```bash
# Get configmaps
kubectl get configmaps
kubectl get configmaps -n <namespace>

# Describe configmap
kubectl describe configmap <configmap-name>

# Get configmap data
kubectl get configmap <configmap-name> -o yaml
kubectl get configmap <configmap-name> -o jsonpath='{.data}'

# Create configmap from file
kubectl create configmap <configmap-name> --from-file=<file-path>

# Create configmap from literal
kubectl create configmap <configmap-name> --from-literal=<key>=<value>
```

### Secret Operations

```bash
# Get secrets
kubectl get secrets
kubectl get secrets -n <namespace>

# Describe secret
kubectl describe secret <secret-name>

# Get secret data (base64 encoded)
kubectl get secret <secret-name> -o yaml

# Decode secret data
kubectl get secret <secret-name> -o jsonpath='{.data.<key>}' | base64 -d

# Create secret from literal
kubectl create secret generic <secret-name> --from-literal=<key>=<value>

# Create secret from file
kubectl create secret generic <secret-name> --from-file=<file-path>
```

## Deployment Operations

### Deployment Management

```bash
# Get deployments
kubectl get deployments
kubectl get deployments -n <namespace>

# Describe deployment
kubectl describe deployment <deployment-name>

# Scale deployment
kubectl scale deployment <deployment-name> --replicas=<count>

# Get deployment status
kubectl rollout status deployment/<deployment-name>

# Get deployment history
kubectl rollout history deployment/<deployment-name>
```

### Deployment Updates

```bash
# Update deployment image
kubectl set image deployment/<deployment-name> <container-name>=<new-image>

# Rollback deployment
kubectl rollout undo deployment/<deployment-name>

# Rollback to specific revision
kubectl rollout undo deployment/<deployment-name> --to-revision=<revision>

# Restart deployment
kubectl rollout restart deployment/<deployment-name>

# Pause deployment
kubectl rollout pause deployment/<deployment-name>

# Resume deployment
kubectl rollout resume deployment/<deployment-name>
```

## Namespace Operations

### Namespace Management

```bash
# Get namespaces
kubectl get namespaces

# Create namespace
kubectl create namespace <namespace-name>

# Delete namespace
kubectl delete namespace <namespace-name>

# Get resources in namespace
kubectl get all -n <namespace-name>

# Switch to namespace
kubectl config set-context --current --namespace=<namespace-name>
```

## Storage Operations

### Persistent Volume Operations

```bash
# Get persistent volumes
kubectl get pv

# Describe persistent volume
kubectl describe pv <pv-name>

# Get persistent volume claims
kubectl get pvc
kubectl get pvc -n <namespace>

# Describe persistent volume claim
kubectl describe pvc <pvc-name> -n <namespace>
```

### Storage Class Operations

```bash
# Get storage classes
kubectl get storageclass
kubectl get sc

# Describe storage class
kubectl describe storageclass <storageclass-name>

# Set default storage class
kubectl patch storageclass <storageclass-name> -p '{"metadata": {"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}'
```

## Monitoring and Debugging

### Resource Usage

```bash
# Get node resource usage
kubectl top nodes

# Get pod resource usage
kubectl top pods
kubectl top pods -n <namespace>

# Get container resource usage
kubectl top pods --containers
kubectl top pods --containers -n <namespace>

# Get resource quotas
kubectl get resourcequotas -n <namespace>

# Get limit ranges
kubectl get limitranges -n <namespace>
```

### Events and Logs

```bash
# Get events in namespace
kubectl get events -n <namespace>

# Get events sorted by time
kubectl get events --sort-by=.metadata.creationTimestamp

# Get events for specific resource
kubectl get events --field-selector involvedObject.name=<resource-name>

# Get events for specific type
kubectl get events --field-selector involvedObject.kind=Pod
```

### Debugging Commands

```bash
# Check cluster health
kubectl get componentstatuses

# Check API server health
curl -k https://<api-server>/healthz

# Check etcd health
curl -k https://<api-server>:2379/health

# Get cluster info
kubectl cluster-info dump

# Get cluster info for specific namespace
kubectl cluster-info dump --namespaces <namespace>
```

## ArgoCD Operations

### ArgoCD CLI Installation

```bash
# Install ArgoCD CLI
curl -sSL -o argocd-linux-amd64 https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-amd64
sudo install -m 555 argocd-linux-amd64 /usr/local/bin/argocd
rm argocd-linux-amd64
```

### ArgoCD Application Management

```bash
# Login to ArgoCD
argocd login <argocd-server>

# List applications
argocd app list

# Get application details
argocd app get <app-name>

# Sync application
argocd app sync <app-name>

# Sync application with specific revision
argocd app sync <app-name> --revision <revision>

# Check application sync status
argocd app get <app-name>

# Check application health
argocd app get <app-name> --refresh
```

### ArgoCD Application Operations

```bash
# Create application
argocd app create <app-name> \
  --repo <git-repo> \
  --path <path-in-repo> \
  --dest-server <cluster-server> \
  --dest-namespace <namespace>

# Delete application
argocd app delete <app-name>

# Update application
argocd app set <app-name> --parameter <key>=<value>

# Rollback application
argocd app rollback <app-name> <revision>

# Get application history
argocd app history <app-name>
```

## Helm Operations

### Helm Installation

```bash
# Install Helm
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
```

### Helm Chart Management

```bash
# Add Helm repository
helm repo add <repo-name> <repo-url>

# Update Helm repositories
helm repo update

# Search for charts
helm search repo <chart-name>

# Install chart
helm install <release-name> <chart-name>

# Upgrade chart
helm upgrade <release-name> <chart-name>

# Rollback chart
helm rollback <release-name> <revision>

# Uninstall chart
helm uninstall <release-name>

# Get chart values
helm get values <release-name>

# Get chart history
helm history <release-name>
```

### Helm Chart Development

```bash
# Create new chart
helm create <chart-name>

# Lint chart
helm lint <chart-directory>

# Package chart
helm package <chart-directory>

# Template chart (dry run)
helm template <release-name> <chart-directory>

# Install chart from directory
helm install <release-name> <chart-directory>
```

## Security Operations

### RBAC Operations

```bash
# Get roles
kubectl get roles -n <namespace>

# Get cluster roles
kubectl get clusterroles

# Get role bindings
kubectl get rolebindings -n <namespace>

# Get cluster role bindings
kubectl get clusterrolebindings

# Create role
kubectl create role <role-name> --verb=get,list,watch --resource=pods

# Create role binding
kubectl create rolebinding <binding-name> --role=<role-name> --user=<user-name>
```

### Service Account Operations

```bash
# Get service accounts
kubectl get serviceaccounts -n <namespace>

# Create service account
kubectl create serviceaccount <service-account-name> -n <namespace>

# Get service account token
kubectl get secret $(kubectl get serviceaccount <service-account-name> -n <namespace> -o jsonpath='{.secrets[0].name}') -n <namespace> -o jsonpath='{.data.token}' | base64 -d
```

### Network Policy Operations

```bash
# Get network policies
kubectl get networkpolicies -n <namespace>

# Describe network policy
kubectl describe networkpolicy <policy-name> -n <namespace>
```

## Useful Aliases

### Bash Aliases

Add these to your `~/.bashrc` or `~/.zshrc`:

```bash
# Kubernetes aliases
alias k='kubectl'
alias kg='kubectl get'
alias kd='kubectl describe'
alias kdel='kubectl delete'
alias kaf='kubectl apply -f'
alias kcf='kubectl create -f'
alias kex='kubectl exec -it'
alias klo='kubectl logs -f'
alias kpf='kubectl port-forward'

# Namespace aliases
alias kdev='kubectl -n development'
alias kstage='kubectl -n staging'
alias kprod='kubectl -n production'

# Resource aliases
alias kgp='kubectl get pods'
alias kgs='kubectl get services'
alias kgd='kubectl get deployments'
alias kgi='kubectl get ingress'
alias kgc='kubectl get configmaps'
alias kgsec='kubectl get secrets'

# ArgoCD aliases
alias argo='argocd'
alias argoapp='argocd app'
alias argosync='argocd app sync'
```

### PowerShell Aliases

For Windows PowerShell, add to your profile:

```powershell
# Kubernetes aliases
Set-Alias -Name k -Value kubectl
Set-Alias -Name kg -Value "kubectl get"
Set-Alias -Name kd -Value "kubectl describe"
Set-Alias -Name kdel -Value "kubectl delete"
Set-Alias -Name kaf -Value "kubectl apply -f"
Set-Alias -Name kcf -Value "kubectl create -f"

# Functions for common operations
function kex { kubectl exec -it $args }
function klo { kubectl logs -f $args }
function kpf { kubectl port-forward $args }

# Namespace shortcuts
function kdev { kubectl -n development $args }
function kstage { kubectl -n staging $args }
function kprod { kubectl -n production $args }
```

This cheatsheet covers the most commonly used Kubernetes operations in this project. For more detailed information, refer to the official Kubernetes documentation.