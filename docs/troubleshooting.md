# Troubleshooting Guide

This guide provides solutions for common issues encountered when working with the DevOps project.

## Table of Contents

1. [Infrastructure Issues](#infrastructure-issues)
2. [Kubernetes Issues](#kubernetes-issues)
3. [Application Issues](#application-issues)
4. [CI/CD Issues](#cicd-issues)
5. [GitOps Issues](#gitops-issues)
6. [Monitoring and Logging Issues](#monitoring-and-logging-issues)
7. [Security Issues](#security-issues)
8. [Performance Issues](#performance-issues)
9. [Network Issues](#network-issues)
10. [Storage Issues](#storage-issues)

## Infrastructure Issues

### Terraform Issues

#### Issue: Terraform initialization fails
**Symptoms**: `terraform init` returns errors about provider configuration
**Solution**:
```bash
# Clean Terraform cache
rm -rf .terraform
rm -rf .terraform.lock.hcl

# Re-initialize Terraform
terraform init -upgrade

# Verify provider versions
terraform providers
```

#### Issue: Terraform plan shows unexpected changes
**Symptoms**: Resources are marked for recreation without apparent changes
**Solution**:
```bash
# Refresh Terraform state
terraform refresh

# Show detailed plan
terraform plan -detailed-exitcode

# Check state file for inconsistencies
terraform state list
terraform show
```

#### Issue: K3s cluster creation fails
**Symptoms**: K3s installation script fails or cluster doesn't start
**Solution**:
```bash
# Check system requirements
sudo systemctl status k3s
sudo journalctl -u k3s -f

# Check port conflicts
sudo netstat -tulpn | grep -E '6443|10250|8472'

# Clean up and reinstall
sudo systemctl stop k3s
sudo rm -rf /etc/rancher/k3s/
sudo rm -rf /var/lib/rancher/k3s/
sudo systemctl start k3s
```

### Docker Issues

#### Issue: Docker build fails
**Symptoms**: Multi-stage build fails with errors
**Solution**:
```bash
# Clean Docker build cache
docker builder prune

# Build with no cache
docker build --no-cache -t <image-name> .

# Check Dockerfile syntax
dockerfile_lint Dockerfile

# Build with verbose output
docker build --progress=plain -t <image-name> .
```

#### Issue: Container registry authentication fails
**Symptoms**: Cannot push/pull images from registry
**Solution**:
```bash
# Check registry credentials
echo $CI_REGISTRY_PASSWORD | docker login -u $CI_REGISTRY_USER --password-stdin

# Verify registry URL
printenv CI_REGISTRY

# Test manual login
docker login registry.gitlab.com

# Check token expiration
# Regenerate token if needed
```

## Kubernetes Issues

### Cluster Issues

#### Issue: Cluster not responding
**Symptoms**: kubectl commands timeout or fail
**Solution**:
```bash
# Check cluster status
kubectl cluster-info
kubectl get nodes

# Check kubeconfig
kubectl config view
kubectl config get-contexts

# Test API server connectivity
curl -k https://<api-server>/healthz

# Restart K3s if needed
sudo systemctl restart k3s
```

#### Issue: Nodes not ready
**Symptoms**: Node status shows NotReady
**Solution**:
```bash
# Check node details
kubectl describe node <node-name>

# Check node conditions
kubectl get nodes -o wide

# Check kubelet logs
sudo journalctl -u k3s-agent -f

# Check network connectivity
ping <node-ip>

# Restart node if needed
sudo systemctl restart k3s-agent
```

### Pod Issues

#### Issue: Pods stuck in Pending state
**Symptoms**: Pods remain in Pending status
**Solution**:
```bash
# Check pod events
kubectl describe pod <pod-name> -n <namespace>

# Check node resources
kubectl top nodes
kubectl describe nodes

# Check pod requirements
kubectl get pod <pod-name> -o yaml | grep -A 10 resources

# Check storage availability
kubectl get pv,pvc -A

# Check node selectors and affinity
kubectl get pod <pod-name> -o yaml | grep -A 10 nodeSelector
kubectl get pod <pod-name> -o yaml | grep -A 10 affinity
```

#### Issue: Pods stuck in CrashLoopBackOff
**Symptoms**: Pods restart continuously
**Solution**:
```bash
# Check pod logs
kubectl logs <pod-name> -n <namespace>
kubectl logs <pod-name> -n <namespace> --previous

# Check pod events
kubectl describe pod <pod-name> -n <namespace>

# Check container status
kubectl get pod <pod-name> -n <namespace> -o jsonpath='{.status.containerStatuses[0].state}'

# Debug with interactive shell
kubectl run debug-pod --image=busybox --rm -it -- /bin/sh

# Check resource limits
kubectl get pod <pod-name> -n <namespace> -o yaml | grep -A 5 limits
```

#### Issue: Pods stuck in ImagePullBackOff
**Symptoms**: Pods cannot pull container images
**Solution**:
```bash
# Check image name and tag
kubectl get pod <pod-name> -n <namespace> -o yaml | grep image

# Test image pull manually
docker pull <image-name>:<tag>

# Check registry authentication
kubectl get secret regcred -n <namespace> -o yaml

# Create image pull secret if needed
kubectl create secret docker-registry regcred \
  --docker-server=<registry-server> \
  --docker-username=<username> \
  --docker-password=<password> \
  --docker-email=<email>

# Add image pull secret to service account
kubectl patch serviceaccount default -p '{"imagePullSecrets": [{"name": "regcred"}]}' -n <namespace>
```

### Service Issues

#### Issue: Service not accessible
**Symptoms**: Cannot reach service endpoints
**Solution**:
```bash
# Check service endpoints
kubectl get endpoints <service-name> -n <namespace>

# Check service selector
kubectl get service <service-name> -n <namespace> -o yaml | grep -A 5 selector

# Check pod labels
kubectl get pods -n <namespace> --show-labels

# Test service connectivity
kubectl run test-pod --image=busybox --rm -it -- wget -O- <service-name>.<namespace>.svc.cluster.local

# Check network policies
kubectl get networkpolicies -n <namespace>
```

#### Issue: LoadBalancer service pending
**Symptoms**: External IP not assigned
**Solution**:
```bash
# Check service type
kubectl get service <service-name> -n <namespace> -o yaml | grep type

# For local development, use NodePort or port-forward
kubectl patch service <service-name> -n <namespace> -p '{"spec": {"type": "NodePort"}}'

# Or use port-forward
kubectl port-forward service/<service-name> <local-port>:<service-port> -n <namespace>

# Check MetalLB if using load balancer
kubectl get pods -n metallb-system
```

### Ingress Issues

#### Issue: Ingress not working
**Symptoms**: Cannot access application through ingress
**Solution**:
```bash
# Check ingress controller
kubectl get pods -n ingress-nginx
kubectl logs -n ingress-nginx deployment/ingress-nginx-controller

# Check ingress resource
kubectl get ingress -A
kubectl describe ingress <ingress-name> -n <namespace>

# Check ingress class
kubectl get ingress <ingress-name> -n <namespace> -o yaml | grep ingressClassName

# Test ingress with curl
curl -H "Host: <ingress-host>" http://<ingress-ip>

# Check DNS resolution
nslookup <ingress-host>
```

#### Issue: SSL certificate issues
**Symptoms**: HTTPS not working or certificate errors
**Solution**:
```bash
# Check cert-manager pods
kubectl get pods -n cert-manager

# Check certificate status
kubectl get certificates -A
kubectl describe certificate <certificate-name> -n <namespace>

# Check certificate requests
kubectl get certificaterequests -A
kubectl describe certificaterequest <request-name> -n <namespace>

# Check cluster issuers
kubectl get clusterissuers
kubectl describe clusterissuer <issuer-name>

# Check cert-manager logs
kubectl logs -n cert-manager deployment/cert-manager
```

## Application Issues

### Laravel Issues

#### Issue: Laravel migrations fail
**Symptoms**: Database migration errors
**Solution**:
```bash
# Check database connectivity
kubectl exec -it <laravel-pod> -n <namespace> -- php artisan migrate:status

# Check database configuration
kubectl exec -it <laravel-pod> -n <namespace> -- env | grep DB_

# Run migrations manually
kubectl exec -it <laravel-pod> -n <namespace> -- php artisan migrate --force

# Check migration logs
kubectl logs <laravel-pod> -n <namespace> | grep -i migrate

# Reset and re-run migrations (development only)
kubectl exec -it <laravel-pod> -n <namespace> -- php artisan migrate:fresh --seed
```

#### Issue: Laravel queue not processing
**Symptoms**: Background jobs not executing
**Solution**:
```bash
# Check queue worker status
kubectl get pods -n <namespace> -l app=laravel-worker

# Check queue worker logs
kubectl logs <worker-pod> -n <namespace>

# Check Redis connectivity
kubectl exec -it <laravel-pod> -n <namespace> -- php artisan tinker
>>> Cache::put('test', 'value', 60);
>>> Cache::get('test');

# Restart queue workers
kubectl rollout restart deployment/laravel-worker -n <namespace>

# Check queue configuration
kubectl exec -it <laravel-pod> -n <namespace> -- cat config/queue.php
```

### Next.js Issues

#### Issue: Next.js build fails
**Symptoms**: Build process errors
**Solution**:
```bash
# Check build logs
kubectl logs <nextjs-pod> -n <namespace> | grep -i build

# Check Node.js version
kubectl exec -it <nextjs-pod> -n <namespace> -- node --version

# Check package.json
kubectl exec -it <nextjs-pod> -n <namespace> -- cat package.json

# Test build locally
cd apps/nextjs-frontend
npm install
npm run build

# Check environment variables
kubectl exec -it <nextjs-pod> -n <namespace> -- env | grep -i next
```

#### Issue: Next.js SSR not working
**Symptoms**: Server-side rendering issues
**Solution**:
```bash
# Check SSR logs
kubectl logs <nextjs-pod> -n <namespace> | grep -i ssr

# Test SSR manually
curl -H "User-Agent: Googlebot" http://<nextjs-service>

# Check API connectivity
kubectl exec -it <nextjs-pod> -n <namespace> -- curl http://laravel-backend/api/health

# Check Next.js configuration
kubectl exec -it <nextjs-pod> -n <namespace> -- cat next.config.js
```

## CI/CD Issues

### GitLab CI Issues

#### Issue: Pipeline fails at build stage
**Symptoms**: Docker build fails in CI/CD
**Solution**:
```bash
# Check Dockerfile syntax
dockerfile_lint Dockerfile

# Test build locally
docker build -t test-image .

# Check build context
# Ensure .dockerignore excludes unnecessary files

# Check base image availability
docker pull <base-image>

# Check multi-stage build
# Ensure all stages complete successfully
```

#### Issue: Pipeline fails at test stage
**Symptoms**: Tests fail in CI/CD
**Solution**:
```bash
# Run tests locally
cd apps/laravel-backend && composer test
cd apps/nextjs-frontend && npm test

# Check test environment variables
# Ensure all required variables are set

# Check test database connection
# Ensure test database is accessible

# Check test dependencies
# Ensure all test dependencies are installed
```

#### Issue: Pipeline fails at deploy stage
**Symptoms**: Deployment fails in CI/CD
**Solution**:
```bash
# Check deployment credentials
# Verify KUBE_CONFIG is valid base64
# Verify ArgoCD tokens are valid

# Check cluster connectivity
kubectl cluster-info

# Check ArgoCD connectivity
argocd login <argocd-server>

# Check deployment permissions
kubectl auth can-i create deployments --namespace=<namespace>

# Check resource quotas
kubectl describe namespace <namespace>
```

### ArgoCD Issues

#### Issue: ArgoCD application sync fails
**Symptoms**: Applications show sync errors
**Solution**:
```bash
# Check ArgoCD application status
argocd app get <app-name>

# Check sync status
argocd app sync <app-name>

# Check application logs
argocd app logs <app-name>

# Check resource health
argocd app get <app-name> --refresh

# Force sync
argocd app sync <app-name> --force

# Check ArgoCD server logs
kubectl logs -n argocd deployment/argocd-server
```

#### Issue: ArgoCD cannot connect to Git repository
**Symptoms**: Repository connection errors
**Solution**:
```bash
# Check repository credentials
argocd repo list
argocd repo get <repo-url>

# Test repository access
git clone <repo-url>

# Check SSH keys
argocd repo add <repo-url> --ssh-private-key-path <key-path>

# Check HTTPS credentials
argocd repo add <repo-url> --username <username> --password <password>

# Check repository permissions
# Ensure ArgoCD has read access to repository
```

## Monitoring and Logging Issues

### Prometheus Issues

#### Issue: Prometheus not scraping targets
**Symptoms**: Targets show as down in Prometheus
**Solution**:
```bash
# Check Prometheus configuration
kubectl get configmap prometheus-config -n monitoring -o yaml

# Check service discovery
kubectl exec -it <prometheus-pod> -n monitoring -- wget -O- http://localhost:9090/api/v1/targets

# Check network connectivity
kubectl exec -it <prometheus-pod> -n monitoring -- ping <target-service>

# Check service monitor labels
kubectl get servicemonitor -A
kubectl describe servicemonitor <monitor-name> -n <namespace>

# Check Prometheus logs
kubectl logs <prometheus-pod> -n monitoring
```

#### Issue: Prometheus storage full
**Symptoms**: Prometheus stops ingesting data
**Solution**:
```bash
# Check storage usage
kubectl exec -it <prometheus-pod> -n monitoring -- df -h

# Check retention settings
kubectl get configmap prometheus-config -n monitoring -o yaml | grep retention

# Reduce retention time
kubectl patch configmap prometheus-config -n monitoring -p '{"data":{"prometheus.yml":"global:\\n  scrape_interval: 15s\\n  evaluation_interval: 15s\\n  external_labels:\\n    monitor: \\'prometheus\\'\\n\\n# Reduce retention to 7 days\\nstorage:\\n  tsdb:\\n    retention.time: 7d"}}'

# Restart Prometheus
kubectl rollout restart deployment/prometheus -n monitoring
```

### Grafana Issues

#### Issue: Grafana dashboard not loading
**Symptoms**: Dashboard shows errors or blank
**Solution**:
```bash
# Check Grafana logs
kubectl logs <grafana-pod> -n monitoring

# Check datasource connectivity
kubectl exec -it <grafana-pod> -n monitoring -- wget -O- http://prometheus-server:9090

# Check dashboard JSON
kubectl get configmap <dashboard-config> -n monitoring -o yaml

# Reset Grafana admin password
kubectl exec -it <grafana-pod> -n monitoring -- grafana-cli admin reset-admin-password admin123

# Restart Grafana
kubectl rollout restart deployment/grafana -n monitoring
```

### Loki Issues

#### Issue: Loki not receiving logs
**Symptoms**: No logs visible in Loki
**Solution**:
```bash
# Check Loki configuration
kubectl get configmap loki-config -n logging -o yaml

# Check Promtail configuration
kubectl get configmap promtail-config -n logging -o yaml

# Check Promtail logs
kubectl logs <promtail-pod> -n logging

# Test Loki API
kubectl exec -it <loki-pod> -n logging -- wget -O- http://localhost:3100/ready

# Check log labels
kubectl exec -it <loki-pod> -n logging -- wget -O- http://localhost:3100/loki/api/v1/labels
```

## Security Issues

### Certificate Issues

#### Issue: Certificate expiration
**Symptoms**: SSL certificate warnings
**Solution**:
```bash
# Check certificate expiration
kubectl get certificates -A
kubectl describe certificate <certificate-name> -n <namespace>

# Check cert-manager logs
kubectl logs -n cert-manager deployment/cert-manager

# Force certificate renewal
kubectl delete certificate <certificate-name> -n <namespace>

# Check cluster issuer
kubectl get clusterissuers
kubectl describe clusterissuer <issuer-name>
```

### RBAC Issues

#### Issue: Permission denied errors
**Symptoms**: Users cannot access resources
**Solution**:
```bash
# Check current user permissions
kubectl auth can-i <verb> <resource> --namespace=<namespace>

# Check role bindings
kubectl get rolebindings -n <namespace>
kubectl get clusterrolebindings

# Check service account permissions
kubectl auth can-i <verb> <resource> --as=system:serviceaccount:<namespace>:<service-account>

# Create role if needed
kubectl create role <role-name> --verb=get,list,watch --resource=pods -n <namespace>

# Bind role to user
kubectl create rolebinding <binding-name> --role=<role-name> --user=<username> -n <namespace>
```

### Secret Issues

#### Issue: Secrets not accessible
**Symptoms**: Applications cannot read secrets
**Solution**:
```bash
# Check secret exists
kubectl get secrets -n <namespace>

# Check secret data
kubectl get secret <secret-name> -n <namespace> -o yaml

# Check secret permissions
kubectl auth can-i get secrets --namespace=<namespace>

# Check service account
kubectl get serviceaccount <service-account> -n <namespace> -o yaml

# Check if secret is mounted correctly
kubectl exec -it <pod-name> -n <namespace> -- ls /var/run/secrets/
```

## Performance Issues

### Resource Issues

#### Issue: High CPU usage
**Symptoms**: Applications slow or unresponsive
**Solution**:
```bash
# Check resource usage
kubectl top nodes
kubectl top pods -A

# Check resource limits
kubectl get pods -A -o custom-columns=NAME:.metadata.name,NAMESPACE:.metadata.namespace,CPU_REQUEST:.spec.containers[0].resources.requests.cpu,CPU_LIMIT:.spec.containers[0].resources.limits.cpu

# Check node resources
kubectl describe nodes | grep -A 5 "Allocated resources"

# Scale up resources
kubectl scale deployment <deployment-name> --replicas=<count> -n <namespace>
```

#### Issue: High memory usage
**Symptoms**: Pods getting OOMKilled
**Solution**:
```bash
# Check memory usage
kubectl top pods -A --sort-by=memory

# Check OOMKilled pods
kubectl get pods -A | grep -i oomkilled

# Check memory limits
kubectl get pods -A -o custom-columns=NAME:.metadata.name,NAMESPACE:.metadata.namespace,MEMORY_REQUEST:.spec.containers[0].resources.requests.memory,MEMORY_LIMIT:.spec.containers[0].resources.limits.memory

# Increase memory limits
kubectl patch deployment <deployment-name> -n <namespace> -p '{"spec":{"template":{"spec":{"containers":[{"name":"<container-name>","resources":{"limits":{"memory":"1Gi"}}}]}}}}'
```

## Network Issues

### DNS Issues

#### Issue: DNS resolution fails
**Symptoms**: Cannot resolve service names
**Solution**:
```bash
# Check CoreDNS pods
kubectl get pods -n kube-system | grep coredns

# Check CoreDNS logs
kubectl logs -n kube-system deployment/coredns

# Test DNS resolution
kubectl exec -it <pod-name> -n <namespace> -- nslookup kubernetes.default

# Check DNS service
kubectl get service kube-dns -n kube-system

# Restart CoreDNS
kubectl rollout restart deployment/coredns -n kube-system
```

### Service Discovery Issues

#### Issue: Services not discoverable
**Symptoms**: Cannot connect to services
**Solution**:
```bash
# Check service endpoints
kubectl get endpoints -A

# Check service selector
kubectl get service <service-name> -n <namespace> -o yaml | grep -A 5 selector

# Check pod labels
kubectl get pods -n <namespace> --show-labels

# Test service connectivity
kubectl exec -it <pod-name> -n <namespace> -- wget -O- <service-name>.<namespace>.svc.cluster.local

# Check network policies
kubectl get networkpolicies -n <namespace>
```

## Storage Issues

### Persistent Volume Issues

#### Issue: PVC stuck in Pending
**Symptoms**: Persistent volume claims not bound
**Solution**:
```bash
# Check PVC status
kubectl get pvc -A
kubectl describe pvc <pvc-name> -n <namespace>

# Check storage classes
kubectl get storageclass

# Check provisioner logs
kubectl logs -n local-storage deployment/local-path-provisioner

# Check available storage
kubectl get pv

# Check storage capacity
kubectl describe nodes | grep -A 5 "Capacity"
```

#### Issue: Disk space issues
**Symptoms**: Pods cannot write to storage
**Solution**:
```bash
# Check disk usage
kubectl exec -it <pod-name> -n <namespace> -- df -h

# Check PVC usage
kubectl get pvc -A -o custom-columns=NAME:.metadata.name,NAMESPACE:.metadata.namespace,STORAGECLASS:.spec.storageClassName,SIZE:.spec.resources.requests.storage

# Clean up unused PVCs
kubectl delete pvc <pvc-name> -n <namespace>

# Check local storage path
sudo du -sh /opt/local-path-provisioner/
```

## Getting Help

### Documentation

- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [ArgoCD Documentation](https://argo-cd.readthedocs.io/)
- [Terraform Documentation](https://www.terraform.io/docs/)
- [GitLab CI/CD Documentation](https://docs.gitlab.com/ee/ci/)

### Community Support

- [Kubernetes Slack](https://kubernetes.slack.com/)
- [ArgoCD Slack](https://argoproj.github.io/community/join-slack/)
- [Terraform Community](https://discuss.hashicorp.com/c/terraform-core/27)
- [GitLab Community](https://forum.gitlab.com/)

### Professional Support

If you encounter issues that cannot be resolved with this guide:

1. Check the official documentation for the specific tool
2. Search existing issues in GitHub repositories
3. Ask questions in community forums
4. Contact your DevOps team for assistance
5. Consider professional support from vendors

Remember to always check logs, monitor metrics, and test changes in a development environment before applying to production.