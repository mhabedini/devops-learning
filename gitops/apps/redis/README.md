# Redis GitOps Application

This directory contains the ArgoCD application configuration for deploying Redis, a high-performance in-memory data structure store.

## Overview

Redis is deployed using the official Bitnami Helm chart with production-ready configurations including:
- High availability with Sentinel
- Persistence storage
- Prometheus metrics export
- Security hardening
- Resource management

## Architecture

The deployment includes:
- **Redis Master**: Primary instance for write operations
- **Redis Replica**: Read replica for scaling read operations
- **Redis Sentinel**: High availability and failover management
- **Redis Exporter**: Prometheus metrics collection

## Configuration

### Key Settings

- **Image**: `bitnami/redis:7.2.4-debian-11-r2`
- **Storage**: 8Gi persistent volume per instance
- **Resources**: 
  - Requests: 256Mi memory, 100m CPU
  - Limits: 512Mi memory, 300m CPU
- **Replication**: 1 replica with Sentinel for HA

### Redis Configuration

```
maxmemory 256mb
maxmemory-policy allkeys-lru
save 900 1
save 300 10
save 60 10000
appendonly yes
appendfsync everysec
```

### Security

- Authentication enabled with existing secret
- Non-root user execution (UID 1001)
- Read-only root filesystem where possible
- Dropped capabilities
- Network policies enabled
- Service account with minimal privileges

### High Availability

- Redis Sentinel enabled with quorum of 1
- Automatic failover capabilities
- Persistent storage for data durability
- Pod disruption budgets

## Access

### Internal Access

Redis is accessible within the cluster using the service names:
- **Master**: `redis-master.redis.svc.cluster.local:6379`
- **Replica**: `redis-replica.redis.svc.cluster.local:6379`

### Connection Examples

#### From another pod:
```bash
# Connect to master
redis-cli -h redis-master -a $REDIS_PASSWORD

# Connect to replica
redis-cli -h redis-replica -a $REDIS_PASSWORD
```

#### From application code:
```python
import redis

# Master connection (for writes)
master = redis.Redis(
    host='redis-master.redis.svc.cluster.local',
    port=6379,
    password=os.environ.get('REDIS_PASSWORD'),
    decode_responses=True
)

# Replica connection (for reads)
replica = redis.Redis(
    host='redis-replica.redis.svc.cluster.local', 
    port=6379,
    password=os.environ.get('REDIS_PASSWORD'),
    decode_responses=True
)
```

## Setup Password

⚠️ **Important**: You must create a secret with the Redis password before deploying:

```bash
kubectl create secret generic redis-secret \
  --from-literal=redis-password='your-secure-password-here' \
  -n redis
```

## Monitoring

The deployment includes:
- **Redis Exporter**: Prometheus metrics on port 9121
- **ServiceMonitor**: Automatic Prometheus scraping
- **Grafana Dashboards**: Available for Redis monitoring

### Key Metrics

- Memory usage and fragmentation
- Command statistics
- Connection counts
- Key expiration events
- Replication lag
- Persistence metrics

## Troubleshooting

### Check Pod Status
```bash
kubectl get pods -n redis
```

### View Logs
```bash
# Master logs
kubectl logs -f redis-master-0 -n redis

# Replica logs
kubectl logs -f redis-replica-0 -n redis

# Sentinel logs
kubectl logs -f redis-node-0 -n redis -c sentinel
```

### Check Sentinel Status
```bash
kubectl exec -it redis-node-0 -n redis -c sentinel -- redis-cli -p 26379 sentinel master mymaster
```

### Test Connection
```bash
kubectl exec -it redis-node-0 -n redis -c redis -- redis-cli -a $REDIS_PASSWORD ping
```

### Check Persistence
```bash
kubectl exec -it redis-master-0 -n redis -- ls -la /data
```

## Scaling

To scale the Redis cluster:
1. Update the `replica.replicaCount` value in `application.yaml`
2. Commit and push changes
3. ArgoCD will automatically sync the changes

## Backup and Restore

### Manual Backup
```bash
# Create backup
kubectl exec -it redis-master-0 -n redis -- redis-cli -a $REDIS_PASSWORD bgsave
kubectl exec -it redis-master-0 -n redis -- tar -czf /tmp/redis-backup.tar.gz /data

# Copy backup locally
kubectl cp redis/redis-master-0:/tmp/redis-backup.tar.gz ./redis-backup.tar.gz
```

### Restore from Backup
```bash
# Copy backup to pod
kubectl cp ./redis-backup.tar.gz redis/redis-master-0:/tmp/

# Restore data
kubectl exec -it redis-master-0 -n redis -- tar -xzf /tmp/redis-backup.tar.gz -C /
```

## Updates

To update Redis:
1. Update the image tag in `application.yaml`
2. Review the [Redis release notes](https://raw.githubusercontent.com/redis/redis/7.2/00-RELEASENOTES)
3. Commit and push changes
4. ArgoCD will perform a rolling update

## More Information

- [Redis Documentation](https://redis.io/documentation)
- [Bitnami Redis Helm Chart](https://github.com/bitnami/charts/tree/main/bitnami/redis)
- [Redis Sentinel Documentation](https://redis.io/docs/manual/sentinel/)
- [Redis Best Practices](https://redis.io/docs/manual/patterns/)