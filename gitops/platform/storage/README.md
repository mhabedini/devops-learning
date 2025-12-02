# Storage Platform

Comprehensive storage platform for Kubernetes providing multiple storage classes and CSI drivers for different use cases.

## Overview

The Storage Platform provides a unified solution for persistent storage in Kubernetes with support for:

- **Local Path Storage**: Fast, local storage for development and single-node clusters
- **NFS Client**: Network-attached storage for shared access across nodes
- **Longhorn**: Distributed block storage with replication and backup capabilities
- **Rook-Ceph**: Enterprise-grade distributed storage with object, block, and file storage

## Features

### Local Path Provisioner
- **Fast Performance**: Direct local disk access
- **Simple Setup**: No external dependencies
- **Development Friendly**: Perfect for local development and testing
- **Dynamic Provisioning**: Automatic volume creation and cleanup

### NFS Subdir External Provisioner
- **Shared Storage**: Multiple pods can access the same storage
- **Network Attached**: Storage independent of node failures
- **Cost Effective**: Uses existing NFS infrastructure
- **Dynamic Provisioning**: Automatic subdirectory creation

### Longhorn
- **Distributed Storage**: Replicated across multiple nodes
- **Backup & Restore**: Built-in backup to S3-compatible storage
- **Web UI**: Management interface for volumes and backups
- **Cross-Cluster Replication**: Disaster recovery capabilities

### Rook-Ceph
- **Multi-Protocol**: Block, file, and object storage
- **High Availability**: Self-healing and auto-rebalancing
- **Scalability**: Petabyte-scale storage clusters
- **Enterprise Features**: Erasure coding, thin provisioning

## Storage Classes

### local-path (Default)
```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: local-path
  annotations:
    storageclass.kubernetes.io/is-default-class: "true"
provisioner: rancher.io/local-path
volumeBindingMode: WaitForFirstConsumer
reclaimPolicy: Delete
```

**Use Cases**:
- Development environments
- Single-node clusters
- Applications requiring fast local access
- Temporary or ephemeral workloads

### nfs-client
```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: nfs-client
provisioner: k8s-sigs.io/nfs-subdir-external-provisioner
parameters:
  archiveOnDelete: "false"
allowVolumeExpansion: true
```

**Use Cases**:
- Shared storage across multiple pods
- Content management systems
- File sharing applications
- Legacy application migration

### longhorn
```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: longhorn
provisioner: driver.longhorn.io
parameters:
  numberOfReplicas: "3"
  staleReplicaTimeout: "2880"
allowVolumeExpansion: true
```

**Use Cases**:
- Production databases
- Stateful applications
- Applications requiring high availability
- Backup and disaster recovery

### rook-ceph-block
```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: rook-ceph-block
provisioner: rook-ceph.rbd.csi.ceph.com
parameters:
  clusterID: rook-ceph
  pool: replicapool
  imageFormat: "2"
  imageFeatures: layering
allowVolumeExpansion: true
```

**Use Cases**:
- Enterprise applications
- Large-scale deployments
- Mixed workload environments
- Object storage requirements

## Prerequisites

### Local Path Provisioner
- Kubernetes cluster (1.19+)
- Local disk space on nodes
- Write permissions to `/opt/local-path-provisioner`

### NFS Client Provisioner
- NFS server accessible from all nodes
- NFS utilities installed on nodes
- Network connectivity between nodes and NFS server

### Longhorn
- Kubernetes cluster (1.19+)
- Open-iscsi utility installed on all nodes
- At least 3 nodes for replication
- 2GB RAM per node minimum

### Rook-Ceph
- Kubernetes cluster (1.19+)
- Raw devices available on storage nodes
- Minimum 3 storage nodes
- 4GB RAM per storage node minimum

## Installation

The Storage Platform is deployed via ArgoCD. Individual storage providers can be enabled/disabled as needed.

## Configuration

### Local Path Setup

1. **Prepare Node Paths**:
   ```bash
   # On each node
   sudo mkdir -p /opt/local-path-provisioner
   sudo chmod 777 /opt/local-path-provisioner
   ```

2. **Verify Setup**:
   ```bash
   kubectl get storageclass local-path
   ```

### NFS Client Setup

1. **Configure NFS Server**:
   ```bash
   # On NFS server
   sudo apt install nfs-kernel-server
   sudo mkdir -p /mnt/nfs_share
   sudo chown nobody:nogroup /mnt/nfs_share
   sudo chmod 777 /mnt/nfs_share
   
   # Add to /etc/exports
   echo "/mnt/nfs_share *(rw,sync,no_subtree_check,no_root_squash)" | sudo tee -a /etc/exports
   sudo exportfs -a
   ```

2. **Update Configuration**:
   ```yaml
   nfsSubdir:
     enabled: true
     nfs:
       server: "192.168.1.100"  # Your NFS server IP
       path: /mnt/nfs_share
   ```

### Longhorn Setup

1. **Install Prerequisites**:
   ```bash
   # On all nodes
   sudo apt install open-iscsi
   sudo systemctl enable iscsid
   sudo systemctl start iscsid
   ```

2. **Enable Longhorn**:
   ```yaml
   longhorn:
     enabled: true
   ```

3. **Access UI**:
   ```bash
   kubectl port-forward -n storage svc/longhorn-frontend 8080:80
   # Access at http://localhost:8080
   ```

### Rook-Ceph Setup

1. **Prepare Storage Nodes**:
   ```bash
   # Label storage nodes
   kubectl label node node1 node2 node3 role=storage-node
   
   # Prepare raw devices (don't format them)
   lsblk  # Verify raw devices are available
   ```

2. **Enable Rook-Ceph**:
   ```yaml
   rookCeph:
     enabled: true
   ```

3. **Verify Cluster**:
   ```bash
   kubectl -n storage get cephcluster
   ```

## Usage

### Creating Persistent Volumes

**Local Path**:
```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: local-pvc
spec:
  accessModes:
    - ReadWriteOnce
  storageClassName: local-path
  resources:
    requests:
      storage: 1Gi
```

**NFS**:
```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: nfs-pvc
spec:
  accessModes:
    - ReadWriteMany
  storageClassName: nfs-client
  resources:
    requests:
      storage: 1Gi
```

**Longhorn**:
```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: longhorn-pvc
spec:
  accessModes:
    - ReadWriteOnce
  storageClassName: longhorn
  resources:
    requests:
      storage: 1Gi
```

**Rook-Ceph**:
```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: ceph-pvc
spec:
  accessModes:
    - ReadWriteOnce
  storageClassName: rook-ceph-block
  resources:
    requests:
      storage: 1Gi
```

### Using in Pods

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: app-with-storage
spec:
  containers:
  - name: app
    image: nginx
    volumeMounts:
    - name: storage
      mountPath: /data
  volumes:
  - name: storage
    persistentVolumeClaim:
      claimName: local-pvc
```

## Monitoring

### Storage Metrics

The platform exposes comprehensive storage metrics:

**Local Path**:
- `local_path_provisioner_volumes_total`: Total provisioned volumes
- `local_path_provisioner_volume_capacity_bytes`: Volume capacity
- `local_path_provisioner_operations_total`: Operation counts

**NFS**:
- `nfs_client_volumes_total`: Total NFS volumes
- `nfs_client_volume_capacity_bytes`: Volume capacity
- `nfs_client_operations_total`: Operation counts

**Longhorn**:
- `longhorn_volume_actual_size_bytes`: Actual volume size
- `longhorn_volume_state`: Volume state information
- `longhorn_replica_state`: Replica state information
- `longhorn_backup_count`: Backup count

**Rook-Ceph**:
- `ceph_cluster_total_bytes`: Total cluster capacity
- `ceph_cluster_used_bytes`: Used cluster capacity
- `ceph_pool_max_avail`: Available pool space
- `ceph_osd_up`: OSD up status

### Grafana Dashboards

Import these dashboard IDs:
- **Local Path**: 13623
- **NFS Client**: 13624
- **Longhorn**: 13063
- **Rook-Ceph**: 2842

### Alerts

Pre-configured alerts for:

- Storage capacity warnings (>80% full)
- Volume attachment failures
- Storage provider health issues
- Performance degradation
- Backup failures (Longhorn)

## Security

### Network Policies

Restrictive network policies for storage components:

- **Ingress**: Limited to essential Kubernetes services
- **Egress**: Restricted to necessary storage operations

### RBAC

Minimal permissions:

- **Storage Classes**: Read access for all users
- **Persistent Volumes**: Full access for storage controllers
- **Persistent Volume Claims**: Namespace-scoped access

### Security Context

- **Non-root execution**: All components run as non-root
- **Read-only filesystem**: Where applicable
- **Capability dropping**: All unnecessary capabilities dropped
- **Seccomp profiles**: Runtime default profiles

## Troubleshooting

### Common Issues

1. **Local Path Issues**:
   ```bash
   # Check node path permissions
   ls -la /opt/local-path-provisioner/
   
   # View provisioner logs
   kubectl logs -n storage deployment/local-path-provisioner
   ```

2. **NFS Mount Failures**:
   ```bash
   # Test NFS connectivity
   showmount -e <nfs-server-ip>
   
   # Check NFS client logs
   kubectl logs -n storage deployment/nfs-client-provisioner
   ```

3. **Longhorn Issues**:
   ```bash
   # Check Longhorn manager logs
   kubectl logs -n storage deployment/longhorn-manager
   
   # Verify node conditions
   kubectl get nodes -o wide
   
   # Check volume status
   kubectl get volumes -n storage
   ```

4. **Rook-Ceph Issues**:
   ```bash
   # Check Ceph cluster status
   kubectl -n storage get cephcluster
   
   # View Ceph operator logs
   kubectl logs -n storage deployment/rook-ceph-operator
   
   # Check OSD status
   kubectl -n storage get cephosds
   ```

### Debug Commands

```bash
# Check storage classes
kubectl get storageclass

# View persistent volumes
kubectl get pv

# Check persistent volume claims
kubectl get pvc --all-namespaces

# View storage pod status
kubectl get pods -n storage

# Check storage events
kubectl get events --field-selector involvedObject.kind=PersistentVolumeClaim

# Test storage performance
kubectl run perf-test --image=nginx --rm -it -- /bin/bash
# Inside pod: dd if=/dev/zero of=/data/test bs=1M count=100
```

### Performance Tuning

**Local Path**:
- Use SSD storage for better performance
- Ensure sufficient disk space on nodes
- Monitor disk I/O utilization

**NFS**:
- Optimize NFS server configuration
- Use appropriate mount options
- Monitor network latency

**Longhorn**:
- Increase replica count for better availability
- Use dedicated storage network
- Enable compression for better space utilization

**Rook-Ceph**:
- Use SSDs for OSD journals
- Configure appropriate CRUSH rules
- Monitor OSD utilization and rebalance

## Maintenance

### Backup and Recovery

**Local Path**:
```bash
# Backup local volumes
kubectl get pv -o yaml > pv-backup.yaml

# Backup node data
tar -czf local-storage-backup.tar.gz /opt/local-path-provisioner/
```

**NFS**:
```bash
# NFS server backup
tar -czf nfs-backup.tar.gz /mnt/nfs_share/
```

**Longhorn**:
```bash
# Create backup
kubectl apply -f backup-policy.yaml

# Restore from backup
kubectl apply -f restore-policy.yaml
```

**Rook-Ceph**:
```bash
# Export cluster configuration
kubectl -n storage get cephcluster -o yaml > ceph-cluster-backup.yaml
```

### Upgrades

1. **Check current versions**:
   ```bash
   kubectl get deployments -n storage -o wide
   ```

2. **Update via ArgoCD**:
   - Update target revision in Application resource
   - Sync application

3. **Verify upgrade**:
   ```bash
   kubectl rollout status deployment -n storage
   ```

## Best Practices

### Storage Selection

- **Local Path**: Development, single-node clusters, fast I/O requirements
- **NFS**: Shared access, content management, legacy applications
- **Longhorn**: Production workloads, high availability, backup requirements
- **Rook-Ceph**: Enterprise applications, large scale, mixed workloads

### Capacity Planning

- Monitor storage utilization regularly
- Implement capacity alerts at 80% usage
- Plan for growth with appropriate storage classes
- Use volume expansion where supported

### Performance Optimization

- Choose appropriate storage class for workload
- Monitor I/O performance metrics
- Use dedicated storage networks for distributed storage
- Implement proper backup strategies

## References

- [Kubernetes Storage Documentation](https://kubernetes.io/docs/concepts/storage/)
- [Local Path Provisioner](https://github.com/rancher/local-path-provisioner)
- [NFS Subdir External Provisioner](https://github.com/kubernetes-sigs/nfs-subdir-external-provisioner)
- [Longhorn Documentation](https://longhorn.io/docs/)
- [Rook-Ceph Documentation](https://rook.io/docs/rook/latest/ceph-storage.html)

## Support

For issues and questions:
- Check the [troubleshooting section](#troubleshooting)
- Review storage component logs
- Consult the respective documentation
- Monitor storage metrics and alerts