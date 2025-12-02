# SOPS Operator

SOPS (Secrets OPerationS) Operator for Kubernetes provides automated encryption and decryption of Kubernetes secrets using Mozilla SOPS.

## Overview

The SOPS Operator integrates Mozilla SOPS with Kubernetes, enabling:
- **Automated Secret Encryption**: Encrypt secrets at rest using various backends (Age, GPG, KMS)
- **GitOps Integration**: Store encrypted secrets in Git repositories safely
- **Multi-Backend Support**: Age, GPG, AWS KMS, GCP KMS, Azure Key Vault
- **Kubernetes Native**: Custom resources for managing encryption keys and policies

## Features

- **Age Encryption**: Modern, simple, and secure encryption
- **GPG Support**: Traditional GPG-based encryption
- **KMS Integration**: Cloud provider key management services
- **Webhook Integration**: Automatic encryption/decryption
- **Monitoring**: Prometheus metrics and Grafana dashboards
- **Security Hardening**: Non-root execution, network policies, RBAC

## Prerequisites

- Kubernetes cluster (1.19+)
- ArgoCD installed and configured
- Helm 3.x
- Age or GPG keys for encryption (depending on your setup)

## Installation

The SOPS Operator is deployed via ArgoCD. The configuration is automatically synced to your cluster.

## Configuration

### Age Encryption Setup

1. **Generate Age Key**:
   ```bash
   age-keygen -o age.key
   ```

2. **Create Kubernetes Secret**:
   ```bash
   kubectl create secret generic sops-age \
     --from-file=age.key \
     --namespace=security
   ```

3. **Configure SOPS**:
   ```yaml
   creation_rules:
     - path_regex: .*\.yaml$
       age: 'age1ql3z7hjy54pw3hyww5ayyjfg87zfm9pms5t00sst0q3rrct0vqcys0s3r5'
   ```

### GPG Encryption Setup

1. **Generate GPG Key**:
   ```bash
   gpg --full-generate-key
   ```

2. **Export Public Key**:
   ```bash
   gpg --export --armor your-email@example.com > public.key
   ```

3. **Create Kubernetes Secret**:
   ```bash
   kubectl create secret generic sops-gpg \
     --from-file=public.key \
     --namespace=security
   ```

## Usage

### Encrypting Secrets

1. **Create SOPS-encrypted file**:
   ```bash
   sops -e -i secret.yaml
   ```

2. **Apply to cluster**:
   ```bash
   kubectl apply -f secret.yaml
   ```

### Creating Encrypted Secrets

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: myapp-secrets
  namespace: default
  annotations:
    sops.mozilla.org/encrypted: "true"
type: Opaque
data:
  # Encrypted content will be automatically decrypted by the operator
  database-password: <encrypted-content>
  api-key: <encrypted-content>
```

### Using with Helm

```yaml
# values.yaml
sops:
  enabled: true
  provider: age
  age:
    key: |
      # Your age private key content
```

## Monitoring

### Prometheus Metrics

The SOPS Operator exposes the following metrics:

- `sops_encryption_operations_total`: Total encryption operations
- `sops_decryption_operations_total`: Total decryption operations
- `sops_operation_duration_seconds`: Operation duration
- `sops_operation_errors_total`: Total operation errors

### Grafana Dashboard

Import the SOPS Operator dashboard (ID: 1860) from Grafana Labs:

1. Navigate to Grafana → Create → Import
2. Enter dashboard ID: 1860
3. Select Prometheus data source
4. Click Import

### Alerts

Pre-configured alerts for:

- High encryption/decryption error rate
- Operator health issues
- Certificate expiration
- Resource exhaustion

## Security

### Network Policies

The operator includes restrictive network policies:

- **Ingress**: Only allows traffic from kube-system and monitoring namespaces
- **Egress**: Restricted to essential Kubernetes services

### RBAC

Minimal RBAC permissions:

- **Secrets**: Read/write access to secrets with `sops.mozilla.org/encrypted` annotation
- **ConfigMaps**: Read access for configuration
- **Events**: Create events for audit logging

### Security Context

- **Non-root execution**: Runs as user ID 1000
- **Read-only filesystem**: Prevents runtime modifications
- **No privilege escalation**: Drops all capabilities
- **Seccomp profile**: Uses runtime default profile

## Troubleshooting

### Common Issues

1. **Encryption/Decryption Failures**:
   ```bash
   # Check operator logs
   kubectl logs -n security deployment/sops-operator
   
   # Verify key secrets
   kubectl get secrets -n security
   ```

2. **Webhook Issues**:
   ```bash
   # Check webhook configuration
   kubectl get validatingwebhookconfigurations
   kubectl get mutatingwebhookconfigurations
   ```

3. **Certificate Issues**:
   ```bash
   # Check certificate validity
   kubectl get secrets -n security | grep sops
   ```

### Debug Commands

```bash
# Check operator status
kubectl get pods -n security -l app.kubernetes.io/name=sops-operator

# View operator logs
kubectl logs -n security -l app.kubernetes.io/name=sops-operator -f

# Check encryption status
kubectl get secrets --all-namespaces -o json | \
  jq -r '.items[] | select(.metadata.annotations["sops.mozilla.org/encrypted"] == "true") | .metadata.name'

# Test encryption
kubectl create secret generic test-secret \
  --from-literal=test=value \
  --dry-run=client -o yaml | \
  sops -e /dev/stdin
```

### Performance Tuning

For high-volume environments:

1. **Increase resource limits**:
   ```yaml
   operator:
     resources:
       limits:
         cpu: 1000m
         memory: 1Gi
   ```

2. **Enable horizontal scaling**:
   ```yaml
   operator:
     replicaCount: 3
   ```

3. **Optimize encryption settings**:
   ```yaml
   sops:
     encrypted_suffix: encrypted
     mac_only_encrypted: true
   ```

## Integration

### ArgoCD Integration

The operator automatically decrypts secrets during ArgoCD sync:

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: myapp
spec:
  source:
    path: manifests
    repoURL: https://github.com/example/myapp
    targetRevision: main
  destination:
    server: https://kubernetes.default.svc
    namespace: default
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
```

### Flux Integration

For Flux CD users:

```yaml
apiVersion: kustomize.toolkit.fluxcd.io/v1
kind: Kustomization
metadata:
  name: myapp
spec:
  interval: 10m
  path: ./manifests
  prune: true
  sourceRef:
    kind: GitRepository
    name: myapp
  decryption:
    provider: sops
    secretRef:
      name: sops-age
```

## Maintenance

### Backup and Recovery

1. **Backup encryption keys**:
   ```bash
   kubectl get secret sops-age -n security -o yaml > sops-age-backup.yaml
   ```

2. **Rotate encryption keys**:
   ```bash
   # Generate new age key
   age-keygen -o new-age.key
   
   # Update secret
   kubectl create secret generic sops-age-new \
     --from-file=new-age.key \
     --namespace=security --dry-run=client -o yaml | \
     kubectl apply -f -
   ```

### Upgrades

1. **Check current version**:
   ```bash
   kubectl get deployment sops-operator -n security -o json | \
     jq -r '.spec.template.spec.containers[0].image'
   ```

2. **Upgrade via ArgoCD**:
   - Update the `targetRevision` in the Application resource
   - Sync the application

3. **Verify upgrade**:
   ```bash
   kubectl rollout status deployment/sops-operator -n security
   ```

## References

- [Mozilla SOPS Documentation](https://github.com/mozilla/sops)
- [SOPS Operator GitHub](https://github.com/isindir/sops-ops)
- [Age Encryption](https://age-encryption.org/)
- [Kubernetes Secrets Management](https://kubernetes.io/docs/concepts/configuration/secret/)

## Support

For issues and questions:
- Check the [troubleshooting section](#troubleshooting)
- Review operator logs
- Consult the [SOPS documentation](https://github.com/mozilla/sops)
- Open an issue in the SOPS Operator repository