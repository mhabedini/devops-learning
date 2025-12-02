# ELK Stack GitOps Platform Application

This directory contains the ArgoCD application configuration for deploying the ELK (Elasticsearch, Logstash, Kibana) Stack for centralized logging and analytics.

## Overview

The ELK Stack provides a complete logging solution:
- **Elasticsearch**: Distributed search and analytics engine
- **Logstash**: Data processing pipeline for ingesting logs
- **Kibana**: Visualization and exploration interface
- **Filebeat** (optional): Log shipper and file prospector

## Architecture

```
Application Logs → Filebeat → Logstash → Elasticsearch → Kibana
     ↓              ↓           ↓             ↓           ↓
   Container      Shipper    Processor     Storage    Dashboard
   Logs          & Forwarder  & Filter     & Search   & Viz
```

## Components

### Elasticsearch
- **Version**: 8.11.1
- **Storage**: 20Gi persistent volume
- **Memory**: 512MB heap (1GB container limit)
- **Replicas**: 1 (single-node for development)
- **Features**: Full-text search, analytics, REST API

### Kibana
- **Version**: 8.11.1
- **Port**: 5601
- **Memory**: 512MB (1GB container limit)
- **Access**: Web interface at `https://kibana.local.dev`
- **Features**: Data visualization, dashboards, exploration

### Logstash
- **Version**: 8.11.1
- **Ports**: 5044 (Beats), 8080 (HTTP), 5000 (TCP/UDP)
- **Memory**: 512MB (1GB container limit)
- **Storage**: 5Gi persistent volume for processing
- **Features**: Data processing, filtering, enrichment

## Configuration

### Elasticsearch Settings

```yaml
cluster.name: elk-cluster
network.host: 0.0.0.0
discovery.type: single-node
xpack.security.enabled: false
```

### Logstash Pipeline

The default pipeline configuration:
- **Input**: Beats (5044), TCP (5000), UDP (5000)
- **Filter**: Environment/service field extraction, timestamp parsing
- **Output**: Elasticsearch with daily indices

### Kibana Configuration

```yaml
server.host: 0.0.0.0
server.port: 5601
elasticsearch.hosts: ["http://elk-stack-elasticsearch:9200"]
```

## Access

Once deployed, access the components:

### Kibana Web Interface
- **URL**: `https://kibana.local.dev`
- **TLS**: Automatic SSL via cert-manager

### Elasticsearch API
- **Endpoint**: `http://elk-stack-elasticsearch:9200`
- **Health Check**: `GET /_cluster/health`

### Logstash Inputs
- **Beats**: `elk-stack-logstash:5044`
- **HTTP**: `elk-stack-logstash:8080`
- **TCP**: `elk-stack-logstash:5000`
- **UDP**: `elk-stack-logstash:5000`

## Usage

### 1. Check Cluster Health
```bash
kubectl exec -it deployment/elk-stack-elasticsearch -n elk -- curl -X GET "localhost:9200/_cluster/health?pretty"
```

### 2. Create Index Pattern in Kibana
1. Navigate to `https://kibana.local.dev`
2. Go to Stack Management → Index Patterns
3. Create pattern: `logstash-*`
4. Select `@timestamp` as time field

### 3. Send Test Log
```bash
curl -X POST "http://elk-stack-logstash:8080" \
  -H "Content-Type: application/json" \
  -d '{
    "message": "Test log entry",
    "service": "test-app",
    "environment": "development",
    "level": "info"
  }'
```

### 4. View Logs in Kibana
1. Go to Discover in Kibana
2. Select the `logstash-*` index pattern
3. Filter by time range and fields

## Log Shipping

### Filebeat (Optional)
Enable Filebeat to collect container logs:
```bash
helm upgrade elk-stack elastic/elastic-stack --set filebeat.enabled=true
```

### Application Integration

#### Python Application
```python
import logging
import logstash

logger = logging.getLogger('python-logstash-logger')
logger.setLevel(logging.INFO)

# Logstash TCP handler
logstash_handler = logstash.TCPLogstashHandler('elk-stack-logstash', 5000, version=1)
logger.addHandler(logstash_handler)

# Log messages
logger.info('python-logstash: test log message', extra={'service': 'my-app'})
```

#### Node.js Application
```javascript
const winston = require('winston');
const { LogstashTransport } = require('winston-logstash');

const logger = winston.createLogger({
  transports: [
    new LogstashTransport({
      host: 'elk-stack-logstash',
      port: 5000,
      meta: { service: 'my-app', environment: 'development' }
    })
  ]
});

logger.info('Node.js application log');
```

## Security

### Network Policies
- Restricted ingress to necessary ports
- Internal cluster communication only
- No external access to Elasticsearch/Logstash

### Security Context
- Non-root user execution (UID 1000)
- Read-only root filesystem where possible
- Dropped capabilities
- Resource limits enforced

### TLS/SSL
- Kibana accessible via HTTPS
- Automatic certificate management via cert-manager
- Internal communication over cluster network

## Monitoring

### Prometheus Metrics
- Elasticsearch exporter metrics
- Logstash monitoring API
- Kibana status endpoint

### Key Metrics
- **Elasticsearch**: Cluster health, node stats, index metrics
- **Logstash**: Event processing rates, pipeline stats
- **Kibana**: Response times, error rates

## Troubleshooting

### Check Pod Status
```bash
kubectl get pods -n elk
```

### View Logs
```bash
# Elasticsearch
kubectl logs -f deployment/elk-stack-elasticsearch -n elk

# Logstash
kubectl logs -f deployment/elk-stack-logstash -n elk

# Kibana
kubectl logs -f deployment/elk-stack-kibana -n elk
```

### Check Services
```bash
kubectl get svc -n elk
```

### Test Elasticsearch
```bash
kubectl exec -it deployment/elk-stack-elasticsearch -n elk -- curl -X GET "localhost:9200/_cat/health?v"
```

### Check Indices
```bash
kubectl exec -it deployment/elk-stack-elasticsearch -n elk -- curl -X GET "localhost:9200/_cat/indices?v"
```

### Pipeline Testing
```bash
# Test Logstash pipeline
kubectl exec -it deployment/elk-stack-logstash -n elk -- curl -X GET "localhost:9600/_node/stats/pipelines"
```

## Performance Tuning

### Elasticsearch
- Adjust heap size based on available memory
- Configure appropriate shard counts
- Enable index lifecycle management
- Optimize field mappings

### Logstash
- Tune pipeline workers and batch size
- Configure persistent queues for reliability
- Optimize filter plugins
- Monitor event processing rates

### Kibana
- Configure caching settings
- Optimize dashboard queries
- Set up index patterns efficiently

## Storage Management

### Index Lifecycle
```bash
# Create index lifecycle policy
PUT _ilm/policy/logstash-policy
{
  "policy": {
    "phases": {
      "hot": {
        "actions": {}
      },
      "delete": {
        "min_age": "7d",
        "actions": {
          "delete": {}
        }
      }
    }
  }
}
```

### Index Templates
```bash
# Create index template
PUT _index_template/logstash-template
{
  "index_patterns": ["logstash-*"],
  "template": {
    "settings": {
      "number_of_shards": 1,
      "number_of_replicas": 0,
      "index.lifecycle.name": "logstash-policy"
    }
  }
}
```

## Updates

To update the ELK Stack:
1. Update the chart version in `application.yaml`
2. Review the [Elastic release notes](https://www.elastic.co/guide/en/elasticsearch/reference/current/release-notes.html)
3. Check compatibility between components
4. Test in development environment first
5. Perform rolling updates via ArgoCD

## More Information

- [Elasticsearch Documentation](https://www.elastic.co/guide/en/elasticsearch/reference/current/index.html)
- [Kibana Documentation](https://www.elastic.co/guide/en/kibana/current/index.html)
- [Logstash Documentation](https://www.elastic.co/guide/en/logstash/current/index.html)
- [Elastic Helm Charts](https://github.com/elastic/helm-charts)
- [ELK Stack Best Practices](https://www.elastic.co/guide/en/elasticsearch/reference/current/best-practices.html)