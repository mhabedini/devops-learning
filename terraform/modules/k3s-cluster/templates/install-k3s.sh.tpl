#!/bin/bash
# K3s Installation Script

set -e

CLUSTER_NAME="${cluster_name}"
K3S_VERSION="${k3s_version}"
NETWORK_CIDR="${network_cidr}"
SERVICE_CIDR="${service_cidr}"

echo "Installing K3s cluster: $CLUSTER_NAME"
echo "Version: $K3S_VERSION"
echo "Network CIDR: $NETWORK_CIDR"
echo "Service CIDR: $SERVICE_CIDR"

# Create K3s configuration directory
mkdir -p /etc/rancher/k3s

# Create K3s configuration file
cat > /etc/rancher/k3s/k3s.yaml <<EOF
# K3s Configuration for $CLUSTER_NAME
write-kubeconfig-mode: "644"
cluster-cidr: "$NETWORK_CIDR"
service-cidr: "$SERVICE_CIDR"
cluster-dns: "10.43.0.10"
cluster-domain: "cluster.local"

# Disable unnecessary components for local development
disable:
  - traefik
  - servicelb
  - metrics-server

# Enable useful features
secrets-encryption: true

# TLS configuration
tls-san:
  - "localhost"
  - "127.0.0.1"
  - "k3s.local"

# Network configuration
flannel-backend: "vxlan"

# Node configuration  
node-label:
  - "node-role.kubernetes.io/worker=true"
  - "environment=development"
EOF

# Install K3s with configuration file
curl -sfL https://get.k3s.io | INSTALL_K3S_VERSION="$K3S_VERSION" sh -s - \
  --config /etc/rancher/k3s/k3s.yaml \
  --cluster-init

# Wait for cluster to be ready
echo "Waiting for cluster to be ready..."
sleep 30

# Verify installation
if kubectl get nodes; then
    echo "K3s cluster installed successfully!"
else
    echo "Failed to install K3s cluster"
    exit 1
fi

# Export kubeconfig
cp /etc/rancher/k3s/k3s.yaml ./kubeconfig
sed -i 's/127.0.0.1/localhost/g' ./kubeconfig

echo "Cluster setup complete!"
echo "Kubeconfig saved to ./kubeconfig"
echo "Configuration saved to /etc/rancher/k3s/k3s.yaml"