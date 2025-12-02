#!/bin/bash
# K3s Cluster Validation Script
# This script validates that the K3s cluster is properly installed and functional

set -e

CLUSTER_NAME="${cluster_name}"
K3S_VERSION="${k3s_version}"
NETWORK_CIDR="${network_cidr}"
SERVICE_CIDR="${service_cidr}"

echo "Validating K3s cluster: $CLUSTER_NAME"
echo "Expected Version: $K3S_VERSION"
echo "Network CIDR: $NETWORK_CIDR"
echo "Service CIDR: $SERVICE_CIDR"
echo "==================================="

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to validate K3s installation
validate_k3s_installation() {
    echo "1. Checking K3s installation..."
    
    if ! command_exists k3s; then
        echo "❌ K3s binary not found"
        return 1
    fi
    
    local installed_version
    installed_version=$(k3s --version | grep -o 'v[0-9]\+\.[0-9]\+\.[0-9]\++k3s[0-9]\+' || echo "unknown")
    
    if [[ "$installed_version" == "$K3S_VERSION" ]]; then
        echo "✅ K3s version matches: $installed_version"
    else
        echo "⚠️  K3s version mismatch. Expected: $K3S_VERSION, Found: $installed_version"
    fi
    
    if systemctl is-active --quiet k3s; then
        echo "✅ K3s service is running"
    else
        echo "❌ K3s service is not running"
        return 1
    fi
    
    echo ""
}

# Function to validate kubectl configuration
validate_kubectl_config() {
    echo "2. Checking kubectl configuration..."
    
    if ! command_exists kubectl; then
        echo "❌ kubectl binary not found"
        return 1
    fi
    
    if kubectl cluster-info &>/dev/null; then
        echo "✅ kubectl can connect to cluster"
    else
        echo "❌ kubectl cannot connect to cluster"
        return 1
    fi
    
    local current_context
    current_context=$(kubectl config current-context 2>/dev/null || echo "default")
    echo "✅ Current context: $current_context"
    
    echo ""
}

# Function to validate cluster nodes
validate_cluster_nodes() {
    echo "3. Checking cluster nodes..."
    
    local node_count
    node_count=$(kubectl get nodes -o name | wc -l)
    
    if [[ "$node_count" -gt 0 ]]; then
        echo "✅ Found $node_count node(s) in cluster"
        
        kubectl get nodes -o wide
        echo ""
        
        # Check node status
        local ready_nodes
        ready_nodes=$(kubectl get nodes -o json | jq -r '.items[] | select(.status.conditions[] | select(.type == "Ready" and .status == "True")) | .metadata.name' | wc -l)
        
        if [[ "$ready_nodes" == "$node_count" ]]; then
            echo "✅ All nodes are ready"
        else
            echo "⚠️  Only $ready_nodes out of $node_count nodes are ready"
        fi
    else
        echo "❌ No nodes found in cluster"
        return 1
    fi
    
    echo ""
}

# Function to validate system pods
validate_system_pods() {
    echo "4. Checking system pods..."
    
    local system_pods
    system_pods=$(kubectl get pods -n kube-system -o name | wc -l)
    
    if [[ "$system_pods" -gt 0 ]]; then
        echo "✅ Found $system_pods system pod(s)"
        
        # Check if all system pods are running
        local running_pods
        running_pods=$(kubectl get pods -n kube-system --field-selector=status.phase=Running -o name | wc -l)
        
        if [[ "$running_pods" == "$system_pods" ]]; then
            echo "✅ All system pods are running"
        else
            echo "⚠️  Only $running_pods out of $system_pods system pods are running"
            echo "System pods status:"
            kubectl get pods -n kube-system
        fi
    else
        echo "❌ No system pods found"
        return 1
    fi
    
    echo ""
}

# Function to validate networking
validate_networking() {
    echo "5. Checking cluster networking..."
    
    # Check if CoreDNS is running
    if kubectl get pods -n kube-system -l k8s-app=kube-dns -o name | grep -q .; then
        echo "✅ CoreDNS is deployed"
        
        # Test DNS resolution
        if kubectl run test-dns --image=busybox:1.35 --rm -i --restart=Never -- nslookup kubernetes.default &>/dev/null; then
            echo "✅ DNS resolution is working"
        else
            echo "⚠️  DNS resolution test failed"
        fi
    else
        echo "⚠️  CoreDNS not found"
    fi
    
    # Check service CIDR
    local service_ip_range
    service_ip_range=$(kubectl cluster-info | grep -o 'https://[0-9]\+\.[0-9]\+\.[0-9]\+\.[0-9]\+:' | head -1 | grep -o '[0-9]\+\.[0-9]\+\.[0-9]\+\.[0-9]\+')
    
    if [[ "$service_ip_range" == *"10.43"* ]]; then
        echo "✅ Service CIDR appears to be configured correctly"
    else
        echo "⚠️  Service CIDR configuration may need verification"
    fi
    
    echo ""
}

# Function to validate storage
validate_storage() {
    echo "6. Checking storage configuration..."
    
    # Check if local-path provisioner is running
    if kubectl get pods -n kube-system -l app=local-path-provisioner -o name | grep -q .; then
        echo "✅ Local-path provisioner is deployed"
        
        # Check storage classes
        local storage_classes
        storage_classes=$(kubectl get storageclass -o name | wc -l)
        
        if [[ "$storage_classes" -gt 0 ]]; then
            echo "✅ Found $storage_classes storage class(es)"
            kubectl get storageclass
        else
            echo "⚠️  No storage classes found"
        fi
    else
        echo "⚠️  Local-path provisioner not found"
    fi
    
    echo ""
}

# Function to validate cluster capabilities
validate_cluster_capabilities() {
    echo "7. Checking cluster capabilities..."
    
    # Check if we can create a simple deployment
    echo "Testing deployment creation..."
    
    if kubectl create deployment test-nginx --image=nginx:alpine --replicas=1 &>/dev/null; then
        echo "✅ Can create deployments"
        
        # Wait for deployment to be ready
        sleep 5
        
        if kubectl wait --for=condition=available --timeout=30s deployment/test-nginx &>/dev/null; then
            echo "✅ Deployment can reach ready state"
        else
            echo "⚠️  Deployment failed to reach ready state"
        fi
        
        # Cleanup test deployment
        kubectl delete deployment test-nginx &>/dev/null || true
    else
        echo "❌ Cannot create deployments"
    fi
    
    echo ""
}

# Function to generate validation report
generate_report() {
    echo "==================================="
    echo "K3s Cluster Validation Report"
    echo "Cluster: $CLUSTER_NAME"
    echo "Timestamp: $(date)"
    echo "==================================="
    
    # Summary of validation results
    echo "Validation Summary:"
    echo "- K3s Installation: $(systemctl is-active --quiet k3s && echo '✅ PASS' || echo '❌ FAIL')"
    echo "- kubectl Connectivity: $(kubectl cluster-info &>/dev/null && echo '✅ PASS' || echo '❌ FAIL')"
    echo "- Node Status: $(kubectl get nodes | grep -q Ready && echo '✅ PASS' || echo '❌ FAIL')"
    echo "- System Pods: $(kubectl get pods -n kube-system --field-selector=status.phase=Running | grep -q . && echo '✅ PASS' || echo '❌ FAIL')"
    
    echo ""
    echo "For detailed troubleshooting, check:"
    echo "- K3s logs: journalctl -u k3s -f"
    echo "- System pods: kubectl get pods -n kube-system"
    echo "- Node status: kubectl get nodes -o wide"
    echo "- K3s configuration: cat /etc/rancher/k3s/k3s.yaml"
}

# Main execution
main() {
    echo "Starting K3s cluster validation..."
    
    validate_k3s_installation
    validate_kubectl_config
    validate_cluster_nodes
    validate_system_pods
    validate_networking
    validate_storage
    validate_cluster_capabilities
    
    generate_report
    
    echo "==================================="
    echo "K3s cluster validation completed!"
}

# Run main function
main