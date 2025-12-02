# Cert-Manager Configuration for Local Development

This directory contains cert-manager configurations for managing SSL/TLS certificates in the local Kubernetes cluster.

## Components

- **cert-manager application**: ArgoCD application for deploying cert-manager
- **Local issuers**: Certificate issuers for development and testing

## Certificate Issuers

### Self-Signed Issuer
- **Name**: `selfsigned-issuer`
- **Purpose**: Creates self-signed certificates for testing
- **Use case**: Internal services, development environments

### Local CA Issuer
- **Name**: `local-ca-issuer`
- **Purpose**: Issues certificates signed by a local CA
- **Use case**: Development environments requiring trusted certificates

### Let's Encrypt Staging
- **Name**: `letsencrypt-staging`
- **Purpose**: Let's Encrypt staging environment
- **Use case**: Testing ACME protocol integration
- **Rate limits**: Higher rate limits for testing

### Let's Encrypt Production
- **Name**: `letsencrypt-prod`
- **Purpose**: Let's Encrypt production environment
- **Use case**: Production-like certificates
- **Rate limits**: Standard Let's Encrypt rate limits

## Usage

### Deploy cert-manager
```bash
kubectl apply -f application.yaml
```

### Create local issuers
```bash
kubectl apply -f local-issuers.yaml
```

### Create a certificate
```bash
kubectl apply -f - <<EOF
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: my-app-cert
  namespace: default
spec:
  secretName: my-app-cert-tls
  duration: 2160h # 90 days
  renewBefore: 360h # 15 days
  dnsNames:
    - my-app.localhost
    - my-app.local.dev
  issuerRef:
    name: local-ca-issuer
    kind: ClusterIssuer
EOF
```

### Use certificate in Ingress
```bash
kubectl apply -f - <<EOF
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: my-app-ingress
  namespace: default
  annotations:
    cert-manager.io/cluster-issuer: local-ca-issuer
spec:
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

## Configuration

### Cloudflare DNS Challenge
For DNS-01 challenges with Cloudflare, create the API token secret:

```bash
kubectl create secret generic cloudflare-api-token-secret \
  --from-literal=api-token=your-cloudflare-api-token \
  -n cert-manager
```

### Certificate Duration
Default certificate duration is 90 days with 15-day renewal window.

### Local Development Domains
The local CA issuer includes common development domains:
- localhost
- *.localhost
- *.local.dev
- 127.0.0.1
- ::1

## Troubleshooting

### Check certificate status
```bash
kubectl describe certificate my-app-cert -n default
```

### Check certificate request
```bash
kubectl get certificaterequest -n default
```

### Check challenges
```bash
kubectl get challenge -n default
```

### Check cert-manager logs
```bash
kubectl logs -n cert-manager deployment/cert-manager
```

### Common Issues

1. **Certificate not issued**: Check DNS propagation for DNS-01 challenges
2. **HTTP-01 challenge failing**: Ensure Ingress controller is properly configured
3. **Rate limits**: Use Let's Encrypt staging for testing
4. **DNS propagation**: Allow time for DNS changes to propagate

## Security Notes

- Store Cloudflare API tokens as Kubernetes secrets
- Use appropriate certificate durations (shorter for production)
- Monitor certificate expiration
- Implement certificate rotation procedures
- Use network policies to restrict cert-manager access