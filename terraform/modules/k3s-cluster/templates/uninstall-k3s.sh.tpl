#!/bin/bash
# K3s Uninstall Script
# This script safely removes K3s cluster and related resources

set -e

CLUSTER_NAME="${cluster_name}"
K3S_VERSION="${k3s_version}"

echo "Uninstalling K3s cluster: $CLUSTER_NAME"
echo "Version: $K3S_VERSION"

# Function to cleanup resources
cleanup_resources() {
    echo "Cleaning up Kubernetes resources..."
    
    # Delete all namespaces except default, kube-system, and kube-public
    kubectl get namespaces -o name | grep -v "namespace/default" | grep -v "namespace/kube-system" | grep -v "namespace/kube-public" | xargs -r kubectl delete --timeout=30s || true
    
    # Delete all persistent volumes and claims
    kubectl delete persistentvolumes --all --timeout=30s || true
    kubectl delete persistentvolumeclaims --all --all-namespaces --timeout=30s || true
    
    # Delete all configmaps and secrets (except system ones)
    kubectl get configmaps --all-namespaces -o json | jq -r '.items[] | select(.metadata.namespace != "kube-system") | "configmap/\(.metadata.name) -n \(.metadata.namespace)"' | xargs -r kubectl delete || true
    kubectl get secrets --all-namespaces -o json | jq -r '.items[] | select(.metadata.namespace != "kube-system" and .metadata.namespace != "kube-public") | "secret/\(.metadata.name) -n \(.metadata.namespace)"' | xargs -r kubectl delete || true
    
    echo "Resource cleanup completed."
}

# Function to uninstall K3s
uninstall_k3s() {
    echo "Uninstalling K3s..."
    
    # Check if K3s is installed
    if command -v k3s-uninstall.sh &> /dev/null; then
        echo "Running K3s uninstall script..."
        /usr/local/bin/k3s-uninstall.sh
    elif [ -f /usr/local/bin/k3s ]; then
        echo "K3s found, removing manually..."
        
        # Stop K3s services
        systemctl stop k3s || true
        systemctl disable k3s || true
        
        # Remove K3s binaries
        rm -f /usr/local/bin/k3s
        rm -f /usr/local/bin/kubectl
        rm -f /usr/local/bin/crictl
        
        # Remove K3s data
        rm -rf /etc/rancher/k3s
        rm -rf /var/lib/rancher/k3s
        rm -rf /var/lib/kubelet
        
        # Remove systemd service
        rm -f /etc/systemd/system/k3s.service
        rm -f /etc/systemd/system/k3s.service.env
        
        # Reload systemd
        systemctl daemon-reload
        
        echo "K3s manually uninstalled."
    else
        echo "K3s is not installed."
    fi
}

# Function to cleanup network
cleanup_network() {
    echo "Cleaning up network interfaces and iptables rules..."
    
    # Remove CNI interfaces
    ip link show | grep cni- | awk '{print $2}' | sed 's/://' | xargs -r -I {} ip link delete {} || true
    ip link show | grep flannel | awk '{print $2}' | sed 's/://' | xargs -r -I {} ip link delete {} || true
    ip link show | grep vxlan | awk '{print $2}' | sed 's/://' | xargs -r -I {} ip link delete {} || true
    
    # Flush iptables rules
    iptables -t nat -F || true
    iptables -t mangle -F || true
    iptables -t filter -F || true
    iptables -X || true
    
    # Remove CNI configuration
    rm -rf /etc/cni/net.d || true
    
    echo "Network cleanup completed."
}

# Function to cleanup container runtime
cleanup_containerd() {
    echo "Cleaning up containerd..."
    
    # Stop containerd if running
    systemctl stop containerd || true
    systemctl disable containerd || true
    
    # Remove containerd data
    rm -rf /var/lib/containerd || true
    rm -rf /run/containerd || true
    
    echo "Containerd cleanup completed."
}

# Main execution
main() {
    echo "Starting K3s cluster uninstallation..."
    echo "==================================="
    
    # Check if kubectl is available
    if command -v kubectl &> /dev/null; then
        cleanup_resources
    else
        echo "kubectl not found, skipping resource cleanup."
    fi
    
    uninstall_k3s
    cleanup_network
    cleanup_containerd
    
    # Remove local files
    rm -f ./kubeconfig
    rm -f install-k3s.sh
    
    echo "==================================="
    echo "K3s cluster uninstallation completed!"
    echo "Cluster '$CLUSTER_NAME' has been removed."
}

# Run main function
main