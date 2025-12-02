# Metrics Server Configuration for Local Development

This directory contains Metrics Server configurations for providing resource metrics to the Kubernetes API.

## Overview

Metrics Server is a cluster-wide aggregator of resource usage data. It collects resource metrics from kubelets and exposes them in the Kubernetes API server through the Metrics API for use by Horizontal Pod Autoscaler and Vertical Pod Autoscaler.

## Components

- **Metrics Server Application**: ArgoCD application for deploying Metrics Server
- **Configuration**: Optimized settings for local development clusters

## Features

- **Resource Metrics**: CPU and memory usage metrics
- **HPA/VPA Support**: Enables Horizontal and Vertical Pod Autoscaling
- **Lightweight**: Minimal resource usage for local clusters
- **Secure**: TLS-enabled communication with kubelets
- **Prometheus Integration**: ServiceMonitor for metrics collection

## Configuration

### Resource Requirements
- **CPU Request**: 10m
- **Memory Request**: 32Mi
- **CPU Limit**: 100m
- **Memory Limit**: 128Mi

### Key Settings
- **Metric Resolution**: 15 seconds
- **Secure Port**: 4443
- **TLS**: Enabled with insecure kubelet communication for local clusters
- **Node Address Types**: InternalIP, ExternalIP, Hostname

## Usage

### Deploy Metrics Server
```bash
kubectl apply -f application.yaml
```

### Verify deployment
```bash
kubectl get pods -n kube-system | grep metrics-server
kubectl top nodes
kubectl top pods --all-namespaces
```

### Check metrics API availability
```bash
kubectl get --raw /apis/metrics.k8s.io/v1beta1/nodes
kubectl get --raw /apis/metrics.k8s.io/v1beta1/pods
```

## Testing

### Test node metrics
```bash
kubectl top nodes
```

### Test pod metrics
```bash
kubectl top pods --all-namespaces
kubectl top pods -n default
```

### Create test deployment with HPA
```bash
kubectl apply -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: test-app
  namespace: default
spec:
  replicas: 1
  selector:
    matchLabels:
      app: test-app
  template:
    metadata:
      labels:
        app: test-app
    spec:
      containers:
      - name: test-app
        image: nginx:alpine
        resources:
          requests:
            cpu: 100m
            memory: 128Mi
          limits:
            cpu: 200m
            memory: 256Mi
---
apiVersion: v1
kind: Service
metadata:
  name: test-app-service
  namespace: default
spec:
  selector:
    app: test-app
  ports:
  - port: 80
    targetPort: 80
---
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: test-app-hpa
  namespace: default
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: test-app
  minReplicas: 1
  maxReplicas: 10
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 70
  - type: Resource
    resource:
      name: memory
      target:
        type: Utilization
        averageUtilization: 80
EOF
```

### Generate load to test HPA
```bash
kubectl run load-test --image=busybox --rm -it -- /bin/sh -c "while true; do wget -q -O- http://test-app-service.default.svc.cluster.local; done"
```

### Monitor HPA
```bash
kubectl get hpa test-app-hpa -w
kubectl describe hpa test-app-hpa
```

## Integration

### With Prometheus
Metrics Server includes ServiceMonitor for Prometheus scraping:
```yaml
serviceMonitor:
  enabled: true
  namespace: monitoring
  interval: 30s
```

### With Grafana
Import dashboard ID 12006 for Metrics Server monitoring.

### With Vertical Pod Autoscaler
```bash
kubectl apply -f - <<EOF
apiVersion: autoscaling.k8s.io/v1
kind: VerticalPodAutoscaler
metadata:
  name: test-app-vpa
  namespace: default
spec:
  targetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: test-app
  updatePolicy:
    updateMode: "Auto"
  resourcePolicy:
    containerPolicies:
    - containerName: test-app
      minAllowed:
        cpu: 50m
        memory: 64Mi
      maxAllowed:
        cpu: 500m
        memory: 512Mi
EOF
```

## Troubleshooting

### Check Metrics Server logs
```bash
kubectl logs -n kube-system deployment/metrics-server
```

### Check metrics API
```bash
kubectl api-versions | grep metrics
kubectl get --raw /apis/metrics.k8s.io/v1beta1
```

### Verify service endpoints
```bash
kubectl get endpoints -n kube-system metrics-server
```

### Common Issues

1. **No metrics available**: Check if Metrics Server is running and healthy
2. **HPA not scaling**: Verify metrics are available and thresholds are set correctly
3. **High memory usage**: Adjust resource limits if needed
4. **TLS certificate issues**: Check certificate validity and kubelet communication

## Performance Tuning

### For Large Clusters
Increase metric resolution and resource limits:
```yaml
args:
  - --metric-resolution=30s
resources:
  requests:
    cpu: 50m
    memory: 128Mi
  limits:
    cpu: 200m
    memory: 512Mi
```

### For Development Clusters
Keep minimal resource usage:
```yaml
args:
  - --metric-resolution=60s
resources:
  requests:
    cpu: 10m
    memory: 32Mi
  limits:
    cpu: 100m
    memory: 128Mi
```

## Security Considerations

### RBAC
Metrics Server includes minimal RBAC permissions for reading node and pod metrics.

### Network Policies
Consider implementing network policies to restrict Metrics Server access.

### Audit Logging
Enable audit logging for metrics API access:
```yaml
audit-logging: true
```

## Monitoring

### Key Metrics
- **CPU Usage**: Metrics Server CPU consumption
- **Memory Usage**: Metrics Server memory usage
- **API Latency**: Response time for metrics queries
- **Scrape Duration**: Time to collect metrics from kubelets

### Alerts
```yaml
groups:
- name: metrics-server
  rules:
  - alert: MetricsServerDown
    expr: up{job="metrics-server"} == 0
    for: 5m
    labels:
      severity: critical
    annotations:
      summary: "Metrics Server is down"
      description: "Metrics Server has been down for more than 5 minutes"
  - alert: MetricsServerHighMemoryUsage
    expr: container_memory_usage_bytes{container="metrics-server"} / container_spec_memory_limit_bytes{container="metrics-server"} > 0.8
    for: 10m
    labels:
      severity: warning
    annotations:
      summary: "Metrics Server high memory usage"
      description: "Metrics Server memory usage is above 80%"
```