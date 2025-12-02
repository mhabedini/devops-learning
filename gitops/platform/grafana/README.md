# Grafana GitOps Platform Application

This directory contains the ArgoCD application configuration for deploying Grafana, a powerful monitoring and observability platform with beautiful dashboards.

## Overview

Grafana is deployed with comprehensive monitoring capabilities including:
- Multi-data source support (Prometheus, Elasticsearch, Loki, Jaeger)
- Pre-configured dashboards for Kubernetes and applications
- Alert management and notification channels
- User authentication and role-based access control
- High availability and persistence

## Features

### Data Sources
- **Prometheus**: Metrics collection and alerting
- **Elasticsearch**: Log aggregation and analysis
- **Loki**: Log aggregation (when available)
- **Jaeger**: Distributed tracing (when available)

### Pre-configured Dashboards

#### Kubernetes Dashboards
- **Cluster Health**: Overall cluster status and resource usage
- **Node Views**: Individual node performance and capacity
- **Pod Views**: Pod-level metrics and resource consumption
- **API Server**: Kubernetes API server performance

#### Application Dashboards
- **Redis**: Redis performance metrics and health
- **Meilisearch**: Search engine performance and usage
- **NGINX Ingress**: Load balancer and traffic metrics

### Security
- **Authentication**: Built-in admin user with configurable credentials
- **Authorization**: Role-based access control
- **TLS**: HTTPS with automatic SSL certificates
- **Network Policies**: Restricted network access

## Configuration

### Key Settings

- **Image**: `grafana/grafana:10.2.3`
- **Port**: 3000 (internally), 80 (service)
- **Storage**: 5Gi persistent volume for dashboards and data
- **Resources**: 
  - Requests: 256Mi memory, 100m CPU
  - Limits: 512Mi memory, 200m CPU

### Admin Credentials

⚠️ **Important**: Change the default admin credentials by creating a secret:

```bash
kubectl create secret generic grafana-admin-secret \
  --from-literal=admin-user=admin \
  --from-literal=admin-password='your-secure-password-here' \
  -n monitoring
```

### Data Source Configuration

All data sources are pre-configured with appropriate settings:
- **Prometheus**: Default data source with 30s scrape interval
- **Elasticsearch**: Logstash indices with daily rotation
- **Loki**: Log aggregation with 1000 max lines
- **Jaeger**: Distributed tracing integration

## Access

Once deployed, Grafana will be accessible at:
- **HTTPS**: `https://grafana.local.dev`
- **Login**: Use the admin credentials from the secret

## Usage

### Creating Dashboards

1. Navigate to `https://grafana.local.dev`
2. Click "+" → "Dashboard" → "Add new panel"
3. Select data source and build your query
4. Configure visualization options
5. Save the dashboard

### Importing Dashboards

1. Go to "+" → "Import"
2. Enter dashboard ID from [Grafana Labs](https://grafana.com/grafana/dashboards/)
3. Select appropriate data source
4. Click "Import"

### Setting Up Alerts

1. Edit a panel in your dashboard
2. Go to the "Alert" tab
3. Define alert conditions
4. Configure notification channels
5. Save the dashboard

### Query Examples

#### Prometheus Query
```
rate(container_cpu_usage_seconds_total{container!=""}[5m])
```

#### Elasticsearch Query
```
{"query": {"match": {"level": "error"}}}
```

#### Loki Query
```
{namespace="production"} |= "error"
```

## Monitoring

### Grafana Metrics

Grafana exposes its own metrics for monitoring:
- **HTTP Requests**: Request count and duration
- **Dashboard Usage**: Dashboard views and saves
- **Data Source Health**: Connection status and query performance
- **Alerting**: Alert state changes and notifications

### Key Metrics

- `grafana_stat_totals_*`: Various statistics
- `grafana_http_request_duration_seconds`: Request latency
- `grafana_http_request_total`: Request count
- `grafana_alerting_*`: Alerting related metrics

## Troubleshooting

### Check Pod Status
```bash
kubectl get pods -n monitoring -l app.kubernetes.io/name=grafana
```

### View Logs
```bash
kubectl logs -f deployment/grafana -n monitoring
```

### Check Data Sources
```bash
# Test Prometheus connectivity
kubectl exec -it deployment/grafana -n monitoring -- curl -s http://prometheus-server.monitoring.svc.cluster.local:80/-/healthy

# Test Elasticsearch connectivity
kubectl exec -it deployment/grafana -n monitoring -- curl -s http://elk-stack-elasticsearch.elk.svc.cluster.local:9200/_cluster/health
```

### Reset Admin Password
```bash
kubectl delete secret grafana-admin-secret -n monitoring
kubectl create secret generic grafana-admin-secret \
  --from-literal=admin-user=admin \
  --from-literal=admin-password='new-password' \
  -n monitoring
kubectl rollout restart deployment/grafana -n monitoring
```

### Common Issues

#### Dashboard Not Loading
- Check data source connectivity
- Verify query syntax
- Review browser console for errors

#### High Memory Usage
- Reduce dashboard refresh intervals
- Limit the number of panels per dashboard
- Optimize queries and time ranges

#### Slow Query Performance
- Check data source performance
- Reduce query complexity
- Use appropriate time ranges

## Advanced Configuration

### Custom Dashboards

Create custom dashboards by adding JSON files to the dashboards folder:

```json
{
  "dashboard": {
    "title": "Custom Dashboard",
    "panels": [
      {
        "title": "Panel Title",
        "type": "graph",
        "targets": [
          {
            "expr": "up{job=\"prometheus\"}",
            "legendFormat": "Prometheus Status"
          }
        ]
      }
    ]
  }
}
```

### Notification Channels

Configure notification channels for alerts:
- **Email**: SMTP server settings
- **Slack**: Webhook URL configuration
- **Webhook**: Custom endpoint configuration
- **PagerDuty**: Integration key

### LDAP Integration

Enable LDAP authentication:
```yaml
grafana.ini:
  auth.ldap:
    enabled: true
    config_file: /etc/grafana/ldap.toml
```

## Performance Optimization

### Resource Tuning
- Adjust memory limits based on dashboard complexity
- Configure appropriate CPU requests/limits
- Monitor resource usage patterns

### Query Optimization
- Use efficient query syntax
- Implement proper time range selection
- Cache frequently accessed data

### Dashboard Design
- Limit panel count per dashboard
- Use appropriate visualization types
- Implement proper filtering and grouping

## Updates

To update Grafana:
1. Update the chart version in `application.yaml`
2. Review the [Grafana release notes](https://github.com/grafana/grafana/releases)
3. Check for breaking changes in data source plugins
4. Test dashboards in development environment
5. Update via ArgoCD

## More Information

- [Grafana Documentation](https://grafana.com/docs/)
- [Grafana Labs Dashboards](https://grafana.com/grafana/dashboards/)
- [Grafana Helm Chart](https://github.com/grafana/helm-charts)
- [Grafana Best Practices](https://grafana.com/docs/grafana/latest/best-practices/)
- [Prometheus Query Language](https://prometheus.io/docs/prometheus/latest/querying/basics/)