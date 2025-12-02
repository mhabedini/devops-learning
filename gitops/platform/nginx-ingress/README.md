# NGINX Ingress Controller Configuration

This directory contains NGINX Ingress Controller configurations for the local Kubernetes cluster.

## Components

- **nginx-ingress application**: ArgoCD application for deploying NGINX Ingress Controller
- **Configuration**: Custom configurations for local development
- **Examples**: Sample ingress resources and configurations

## Features

- **Local Development**: Optimized for local development environments
- **SSL/TLS Support**: Integrated with cert-manager for automatic certificates
- **Custom Configurations**: Development-friendly settings
- **Load Balancing**: Round-robin and session affinity options
- **Rate Limiting**: Basic rate limiting for development testing
- **Security Headers**: Security headers for development environments

## Configuration

### Basic Settings
- **Ingress Class**: `nginx`
- **Service Type**: `LoadBalancer` (uses metallb for local clusters)
- **SSL Redirect**: Enabled
- **HSTS**: Disabled for local development
- **Custom Headers**: Development-specific headers

### Performance Settings
- **Worker Processes**: Auto-detected
- **Worker Connections**: 1024
- **Keepalive Timeout**: 65s
- **Client Max Body Size**: 100m

### Security Settings
- **SSL Protocols**: TLSv1.2, TLSv1.3
- **SSL Ciphers**: Modern cipher suite
- **Security Headers**: X-Frame-Options, X-Content-Type-Options
- **Rate Limiting**: 100 requests per second per IP

## Usage

### Deploy NGINX Ingress Controller
```bash
kubectl apply -f application.yaml
```

### Create a basic ingress
```bash
kubectl apply -f - <<EOF
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: my-app-ingress
  namespace: default
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
    nginx.ingress.kubernetes.io/ssl-redirect: "true"
spec:
  ingressClassName: nginx
  tls:
  - hosts:
    - my-app.localhost
    secretName: my-app-cert-tls
  rules:
  - host: my-app.localhost
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: my-app-service
            port:
              number: 80
EOF
```

### Create an ingress with rate limiting
```bash
kubectl apply -f - <<EOF
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: api-ingress
  namespace: default
  annotations:
    nginx.ingress.kubernetes.io/rate-limit: "100"
    nginx.ingress.kubernetes.io/rate-limit-window: "1s"
    nginx.ingress.kubernetes.io/rate-limit-key: "$binary_remote_addr"
spec:
  ingressClassName: nginx
  rules:
  - host: api.localhost
    http:
      paths:
      - path: /api
        pathType: Prefix
        backend:
          service:
            name: api-service
            port:
              number: 80
EOF
```

### Create an ingress with custom headers
```bash
kubectl apply -f - <<EOF
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: webapp-ingress
  namespace: default
  annotations:
    nginx.ingress.kubernetes.io/configuration-snippet: |
      more_set_headers "X-Frame-Options: DENY";
      more_set_headers "X-Content-Type-Options: nosniff";
      more_set_headers "X-XSS-Protection: 1; mode=block";
spec:
  ingressClassName: nginx
  rules:
  - host: webapp.localhost
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: webapp-service
            port:
              number: 80
EOF
```

## Custom Configurations

### Development Optimizations
```yaml
# Development-specific settings
config:
  hsts: "false"
  server-tokens: "true"
  ssl-redirect: "false"
  force-ssl-redirect: "false"
  proxy-body-size: "100m"
  proxy-read-timeout: "300"
  proxy-send-timeout: "300"
```

### Production-like Settings
```yaml
# Production-like settings for testing
config:
  hsts: "true"
  hsts-max-age: "31536000"
  hsts-include-subdomains: "true"
  hsts-preload: "true"
  server-tokens: "false"
  ssl-redirect: "true"
  force-ssl-redirect: "true"
  proxy-body-size: "10m"
  rate-limit-connections: "100"
  rate-limit-requests-per-second: "10"
```

## Troubleshooting

### Check ingress controller status
```bash
kubectl get pods -n ingress-nginx
kubectl logs -n ingress-nginx deployment/ingress-nginx-controller
```

### Check ingress resources
```bash
kubectl get ingress --all-namespaces
kubectl describe ingress my-app-ingress -n default
```

### Test connectivity
```bash
# Test from within the cluster
kubectl run test-pod --image=nginx:alpine --rm -it -- /bin/sh
# Inside the pod:
curl -H "Host: my-app.localhost" http://ingress-nginx-controller.ingress-nginx.svc.cluster.local
```

### Common Issues

1. **Ingress not working**: Check if the ingress class matches
2. **SSL certificate issues**: Verify cert-manager integration
3. **Connection timeouts**: Check service endpoints and health
4. **Rate limiting**: Adjust rate limit annotations
5. **DNS resolution**: Add entries to `/etc/hosts` for local development

## Integration with Other Services

### Cert-Manager Integration
```yaml
annotations:
  cert-manager.io/cluster-issuer: local-ca-issuer
  nginx.ingress.kubernetes.io/ssl-redirect: "true"
```

### Prometheus Monitoring
```yaml
annotations:
  prometheus.io/scrape: "true"
  prometheus.io/port: "10254"
  prometheus.io/path: "/metrics"
```

### External DNS
```yaml
annotations:
  external-dns.alpha.kubernetes.io/hostname: my-app.localhost
  external-dns.alpha.kubernetes.io/ttl: "60"
```