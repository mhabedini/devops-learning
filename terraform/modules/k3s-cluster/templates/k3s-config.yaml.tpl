# K3s Configuration File
# This file contains K3s cluster configuration options

# Cluster configuration
cluster-cidr: ${network_cidr}
service-cidr: ${service_cidr}
cluster-dns: "10.43.0.10"
cluster-domain: "cluster.local"

# Disable unnecessary components for local development
disable:
  - traefik
  - servicelb
  - metrics-server

# Enable useful features
write-kubeconfig-mode: "644"
secrets-encryption: true

# Network configuration
flannel-backend: "vxlan"
flannel-iface: "eth0"

# Node configuration
node-label:
  - "node-role.kubernetes.io/worker=true"
  - "environment=development"

# TLS configuration
tls-san:
  - "localhost"
  - "127.0.0.1"
  - "k3s.local"

# Container runtime configuration
container-runtime-endpoint: "unix:///run/containerd/containerd.sock"

# Kubelet configuration
kubelet-arg:
  - "eviction-hard=imagefs.available<1%,nodefs.available<1%"
  - "eviction-minimum-reclaim=imagefs.available=1%,nodefs.available=1%"

# API Server configuration
kube-apiserver-arg:
  - "audit-log-path=/var/lib/rancher/k3s/server/logs/audit.log"
  - "audit-log-maxage=30"
  - "audit-log-maxbackup=10"
  - "audit-log-maxsize=100"

# Controller Manager configuration
kube-controller-manager-arg:
  - "terminated-pod-gc-threshold=10"

# Scheduler configuration
kube-scheduler-arg:
  - "bind-address=0.0.0.0"

# ETCD configuration
etcd-expose-metrics: true
etcd-snapshot-schedule-cron: "0 */6 * * *"
etcd-snapshot-retention: 5