# Prometheus GitOps Platform Application

This directory contains the ArgoCD application configuration for deploying Prometheus, a powerful monitoring and alerting system for Kubernetes environments.

## Overview

The kube-prometheus-stack provides a complete monitoring solution including:
- **Prometheus**: Time-series database and monitoring system
- **Alertmanager**: Alert routing and management
- **Node Exporter**: Host hardware and OS metrics
- **Kube-state-metrics**: Kubernetes object metrics
- **Prometheus Adapter**: Kubernetes metrics API integration

## Architecture

```
Applications → ServiceMonitors → Prometheus → Alertmanager → Notifications
     ↓              ↓               ↓            ↓              ↓
   Services    Metric Discovery   Storage    Alert Routing   Receivers
   & Pods      & Collection      & Query    & Grouping      (Email, Slack)
```

## Components

### Prometheus Server
- **Version**: v2.48.0
- **Storage**: 10Gi persistent volume
- **Retention**: 10 days, 10GB max size
- **Memory**: 400Mi heap (1Gi container limit)
- **Scrape Interval**: 30s
- **Features**: Service discovery, alerting, federation

### Alertmanager
- **Version**: v0.27.0
- **Storage**: 5Gi persistent volume
- **Memory**: 100Mi (200Mi limit)
- **Features**: Alert grouping, routing, silencing
- **Receivers**: Webhook, email (configurable)

### Node Exporter
- **Version**: v1.7.0
- **Metrics**: CPU, memory, disk, network, system
- **Port**: 9100
- **Security**: Minimal privileges

### Kube-state-metrics
- **Version**: v2.10.1
- **Metrics**: Kubernetes objects (pods, services, deployments)
- **Port**: 8080
- **Security**: Read-only cluster access

### Prometheus Adapter
- **Version**: v0.11.2
- **Purpose**: Kubernetes metrics API server
- **Metrics**: Custom metrics for HPA
- **Integration**: Horizontal Pod Autoscaler

## Configuration

### Prometheus Settings

```yaml
retention: 10d
retentionSize: 10GB
scrapeInterval: 30s
evaluationInterval: 30s
```

### Alertmanager Configuration

Default alert routing:
- **Critical alerts**: Email notifications
- **Warning alerts**: Webhook notifications
- **Group by**: Alertname, cluster, service
- **Repeat interval**: 12 hours

### Scrape Configuration

Pre-configured scrape jobs:
- **API Servers**: Kubernetes API metrics
- **Nodes**: Host system metrics
- **cAdvisor**: Container resource usage
- **Service endpoints**: Application metrics
- **Pods**: Pod-level metrics

## Access

### Prometheus Web Interface
- **URL**: `http://prometheus-server.monitoring.svc.cluster.local:80`
- **Features**: Query interface, targets, alerts, configuration

### Alertmanager Web Interface
- **URL**: `http://prometheus-kube-prometheus-alertmanager.monitoring.svc.cluster.local:9093`
- **Features**: Alert status, silences, routing

## Usage

### 1. Query Metrics

Access Prometheus web interface and run queries:

```promql
# CPU usage rate
rate(container_cpu_usage_seconds_total{container!=""}[5m])

# Memory usage
container_memory_usage_bytes{container!=""}

# HTTP request rate
rate(http_requests_total[5m])

# Pod restart count
increase(kube_pod_container_status_restarts_total[1h])
```

### 2. Check Targets

View discovered targets:
```bash
kubectl exec -it deployment/prometheus-server -n monitoring -- \
  curl -s http://localhost:9090/api/v1/targets | jq '.data.activeTargets[].discoveredLabels'
```

### 3. View Alerts

Check current alerts:
```bash
kubectl exec -it deployment/prometheus-server -n monitoring -- \
  curl -s http://localhost:9090/api/v1/alerts | jq '.data.alerts[]'
```

### 4. Test Alertmanager

Send test alert:
```bash
curl -X POST http://prometheus-kube-prometheus-alertmanager.monitoring.svc.cluster.local:9093/api/v1/alerts \
  -H "Content-Type: application/json" \
  -d '[{
    "labels": {
      "alertname": "TestAlert",
      "severity": "warning"
    },
    "annotations": {
      "summary": "Test alert"
    }
  }]'
```

## Service Monitoring

### ServiceMonitor Example

Create a ServiceMonitor to automatically discover your service metrics:

```yaml
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: my-app
  namespace: default
spec:
  selector:
    matchLabels:
      app: my-app
  endpoints:
    - port: metrics
      interval: 30s
      path: /metrics
```

### PodMonitor Example

Monitor pods directly:

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PodMonitor
metadata:
  name: my-app-pods
  namespace: default
spec:
  selector:
    matchLabels:
      app: my-app
  podMetricsEndpoints:
    - port: metrics
      interval: 30s
      path: /metrics
```

### Pod Annotations

Alternative to ServiceMonitor using annotations:

```yaml
metadata:
  annotations:
    prometheus.io/scrape: "true"
    prometheus.io/port: "8080"
    prometheus.io/path: "/metrics"
```

## Alerting Rules

### Creating Rules

Create a PrometheusRule for custom alerts:

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: my-app-alerts
  namespace: default
spec:
  groups:
    - name: my-app
      rules:
        - alert: HighErrorRate
          expr: rate(http_requests_total{status=~"5.."}[5m]) > 0.1
          for: 5m
          labels:
            severity: warning
          annotations:
            summary: "High error rate detected"
            description: "Error rate is {{ $value }} errors per second"
```

### Built-in Rules

Pre-configured alerts include:
- **Kubernetes**: Pod crashes, resource usage, node health
- **System**: CPU, memory, disk usage
- **Network**: Connectivity issues
- **Applications**: Service availability

## Security

### Network Policies
- Restricted ingress to necessary ports
- Internal cluster communication only
- No external access to Prometheus/Alertmanager

### RBAC
- Minimal required permissions
- Read-only cluster access for metrics
- Separate service accounts per component

### Security Context
- Non-root user execution
- Read-only root filesystem where possible
- Dropped capabilities
- Resource limits enforced

## Monitoring

### Key Metrics

- **Prometheus**: Query rate, ingestion rate, memory usage
- **Alertmanager**: Alert processing rate, notification latency
- **Node Exporter**: System resource usage
- **Kube-state-metrics**: Kubernetes object counts

### Performance Metrics

```promql
# Prometheus ingestion rate
rate(prometheus_tsdb_head_samples_appended_total[5m])

# Prometheus memory usage
process_resident_memory_bytes{job="prometheus"}

# Alertmanager alerts
alertmanager_alerts_received_total
```

## Troubleshooting

### Check Pod Status
```bash
kubectl get pods -n monitoring -l app.kubernetes.io/name=prometheus
```

### View Logs
```bash
# Prometheus
kubectl logs -f deployment/prometheus-server -n monitoring

# Alertmanager
kubectl logs -f deployment/prometheus-kube-prometheus-alertmanager -n monitoring
```

### Check Configuration
```bash
# Prometheus configuration
kubectl exec -it deployment/prometheus-server -n monitoring -- \
  cat /etc/prometheus/config_out/prometheus.env.yaml

# Alertmanager configuration
kubectl exec -it deployment/prometheus-kube-prometheus-alertmanager -n monitoring -- \
  cat /etc/alertmanager/config/alertmanager.yaml
```

### Test Service Discovery
```bash
# Check service discovery
kubectl exec -it deployment/prometheus-server -n monitoring -- \
  curl -s http://localhost:9090/api/v1/targets | jq '.data.activeTargets'
```

### Check Storage
```bash
# Check Prometheus storage
kubectl exec -it deployment/prometheus-server -n monitoring -- \
  du -sh /prometheus

# Check Alertmanager storage
kubectl exec -it deployment/prometheus-kube-prometheus-alertmanager -n monitoring -- \
  du -sh /alertmanager
```

## Performance Tuning

### Prometheus Optimization
- Adjust retention period based on storage capacity
- Configure appropriate scrape intervals
- Use recording rules for complex queries
- Implement federation for multi-cluster setups

### Alertmanager Optimization
- Configure appropriate group intervals
- Use inhibition rules to reduce noise
- Implement proper routing trees
- Configure silences for maintenance

### Resource Management
- Monitor memory usage patterns
- Adjust CPU requests/limits based on load
- Configure appropriate storage classes
- Implement backup strategies

## Updates

To update Prometheus:
1. Update the chart version in `application.yaml`
2. Review the [Prometheus release notes](https://github.com/prometheus/prometheus/releases)
3. Check for breaking changes in configuration
4. Test in development environment first
5. Update via ArgoCD with proper rollout strategy

## More Information

- [Prometheus Documentation](https://prometheus.io/docs/)
- [Prometheus Best Practices](https://prometheus.io/docs/practices/)
- [Alertmanager Documentation](https://prometheus.io/docs/alerting/latest/alertmanager/)
- [Kube-prometheus-stack Helm Chart](https://github.com/prometheus-community/helm-charts/tree/main/charts/kube-prometheus-stack)
- [Prometheus Operator](https://github.com/prometheus-operator/prometheus-operator)