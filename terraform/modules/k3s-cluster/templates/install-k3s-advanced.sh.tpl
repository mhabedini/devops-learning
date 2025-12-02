#!/bin/bash
# K3s installation script with custom configuration
# This script is used by Terraform to install K3s with specific settings

set -e

# Configuration variables
K3S_VERSION="${k3s_version}"
CLUSTER_CIDR="${cluster_cidr}"
SERVICE_CIDR="${service_cidr}"
CLUSTER_DNS="${cluster_dns}"
CLUSTER_DOMAIN="${cluster_domain}"
NODE_NAME="${node_name}"
NODE_IP="${node_ip}"
K3S_TOKEN="${k3s_token}"
INSTALL_MODE="${install_mode}"  # server or agent
SERVER_URL="${server_url}"      # Only for agent mode

# Logging function
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

# Install dependencies
install_dependencies() {
    log "Installing dependencies..."
    
    # Update system
    apt-get update -qq
    
    # Install required packages
    apt-get install -y \
        curl \
        wget \
        jq \
        netcat \
        iptables \
        conntrack \
        socat \
        ipset \
        nfs-common \
        glusterfs-client \
        ceph-common \
        cifs-utils \
        cryptsetup
    
    # Disable swap
    swapoff -a
    sed -i '/ swap / s/^/#/' /etc/fstab
    
    # Enable IP forwarding
    echo "net.ipv4.ip_forward=1" >> /etc/sysctl.conf
    echo "net.ipv6.conf.all.forwarding=1" >> /etc/sysctl.conf
    sysctl -p
    
    # Disable firewall (for development)
    systemctl disable ufw || true
    systemctl stop ufw || true
    
    log "Dependencies installed successfully"
}

# Configure containerd
configure_containerd() {
    log "Configuring containerd..."
    
    mkdir -p /etc/containerd
    cat > /etc/containerd/config.toml <<EOF
version = 2
[plugins."io.containerd.grpc.v1.cri".containerd.runtimes.runc]
  runtime_type = "io.containerd.runc.v2"
  [plugins."io.containerd.grpc.v1.cri".containerd.runtimes.runc.options]
    SystemdCgroup = true
[plugins."io.containerd.grpc.v1.cri".containerd.runtimes.runc.options]
  BinaryName = "/usr/local/bin/runc"
EOF
    
    log "Containerd configured successfully"
}

# Install K3s server
install_k3s_server() {
    log "Installing K3s server..."
    
    # Create K3s configuration
    mkdir -p /etc/rancher/k3s
    cat > /etc/rancher/k3s/config.yaml <<EOF
# K3s server configuration
cluster-cidr: ${CLUSTER_CIDR}
service-cidr: ${SERVICE_CIDR}
cluster-dns: ${CLUSTER_DNS}
cluster-domain: ${CLUSTER_DOMAIN}
node-name: ${NODE_NAME}
node-ip: ${NODE_IP}
token: ${K3S_TOKEN}

# Disable components for lightweight setup
disable: 
  - traefik
  - servicelb
  - metrics-server

# Enable required components
cluster-init: true

# Network configuration
flannel-backend: vxlan
flannel-iface: eth0

# Container runtime
container-runtime-endpoint: unix:///run/containerd/containerd.sock

# API server configuration
tls-san:
  - ${NODE_IP}
  - ${NODE_NAME}
  - localhost
  - 127.0.0.1

# Etcd configuration
etcd-expose-metrics: true
etcd-snapshot-schedule-cron: "0 */6 * * *"
etcd-snapshot-retention: 5

# Logging
v: 2
log: /var/log/k3s-server.log

# Security
secrets-encryption: true

# Feature gates
kube-apiserver-arg:
  - "feature-gates=EphemeralContainers=true"
  - "audit-log-path=/var/log/k3s-audit.log"
  - "audit-log-maxage=30"
  - "audit-log-maxbackup=10"
  - "audit-log-maxsize=100"
  
kube-controller-manager-arg:
  - "feature-gates=EphemeralContainers=true"
  
kube-scheduler-arg:
  - "feature-gates=EphemeralContainers=true"

# Kubelet configuration
kubelet-arg:
  - "feature-gates=EphemeralContainers=true"
  - "max-pods=250"
  - "eviction-hard=memory.available<500Mi,nodefs.available<10%"
  - "eviction-soft=memory.available<1Gi,nodefs.available<15%"
  - "eviction-soft-grace-period=memory.available=2m,nodefs.available=2m"
EOF
    
    # Install K3s
    curl -sfL https://get.k3s.io | INSTALL_K3S_VERSION=${K3S_VERSION} sh -s - server
    
    # Wait for K3s to be ready
    log "Waiting for K3s server to be ready..."
    while ! systemctl is-active --quiet k3s-server; do
        sleep 5
    done
    
    # Configure kubectl
    mkdir -p /home/vagrant/.kube
    cp /etc/rancher/k3s/k3s.yaml /home/vagrant/.kube/config
    chown -R vagrant:vagrant /home/vagrant/.kube
    
    log "K3s server installed successfully"
}

# Install K3s agent
install_k3s_agent() {
    log "Installing K3s agent..."
    
    # Create K3s configuration
    mkdir -p /etc/rancher/k3s
    cat > /etc/rancher/k3s/config.yaml <<EOF
# K3s agent configuration
node-name: ${NODE_NAME}
node-ip: ${NODE_IP}
token: ${K3S_TOKEN}
server: ${SERVER_URL}

# Network configuration
flannel-backend: vxlan
flannel-iface: eth0

# Container runtime
container-runtime-endpoint: unix:///run/containerd/containerd.sock

# Kubelet configuration
kubelet-arg:
  - "feature-gates=EphemeralContainers=true"
  - "max-pods=250"
  - "eviction-hard=memory.available<500Mi,nodefs.available<10%"
  - "eviction-soft=memory.available<1Gi,nodefs.available<15%"
  - "eviction-soft-grace-period=memory.available=2m,nodefs.available=2m"

# Logging
v: 2
log: /var/log/k3s-agent.log
EOF
    
    # Install K3s agent
    curl -sfL https://get.k3s.io | INSTALL_K3S_VERSION=${K3S_VERSION} sh -s - agent
    
    # Wait for K3s agent to be ready
    log "Waiting for K3s agent to be ready..."
    while ! systemctl is-active --quiet k3s-agent; do
        sleep 5
    done
    
    log "K3s agent installed successfully"
}

# Configure kubectl for server
configure_kubectl_server() {
    log "Configuring kubectl..."
    
    # Create kubectl alias for root
    echo 'alias kubectl="k3s kubectl"' >> /root/.bashrc
    
    # Create kubectl completion
    k3s kubectl completion bash > /etc/bash_completion.d/kubectl
    
    # Create useful aliases
    cat >> /root/.bashrc <<'EOF'
# Kubectl aliases
alias k="kubectl"
alias kgp="kubectl get pods"
alias kgs="kubectl get services"
alias kgd="kubectl get deployments"
alias kgn="kubectl get nodes"
alias kaf="kubectl apply -f"
alias kdel="kubectl delete"
alias kdesc="kubectl describe"
alias klogs="kubectl logs"
alias kexec="kubectl exec -it"

# K3s aliases
alias k3s-status="systemctl status k3s-server"
alias k3s-logs="journalctl -u k3s-server -f"
alias k3s-restart="systemctl restart k3s-server"
EOF
    
    log "Kubectl configured successfully"
}

# Install useful tools
install_tools() {
    log "Installing useful tools..."
    
    # Install Helm
    curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
    
    # Install kubectl krew
    (
      set -x; cd "$(mktemp -d)" &&
      OS="$(uname | tr '[:upper:]' '[:lower:]')" &&
      ARCH="$(uname -m | sed -e 's/x86_64/amd64/' -e 's/\(arm\)\(64\)\?.*/\1\2/' -e 's/aarch64$/arm64/')" &&
      KREW="krew-${OS}_${ARCH}" &&
      curl -fsSLO "https://github.com/kubernetes-sigs/krew/releases/latest/download/${KREW}.tar.gz" &&
      tar zxvf "${KREW}.tar.gz" &&
      ./"${KREW}" install krew
    )
    
    # Install useful kubectl plugins
    export PATH="${KREW_ROOT:-$HOME/.krew}/bin:$PATH"
    kubectl krew install ctx
    kubectl krew install ns
    kubectl krew install get-all
    
    log "Tools installed successfully"
}

# Setup local storage
setup_local_storage() {
    log "Setting up local storage..."
    
    # Create local storage directory
    mkdir -p /opt/local-path-provisioner
    chmod 777 /opt/local-path-provisioner
    
    # Create local storage class manifest
    cat > /tmp/local-storage-class.yaml <<EOF
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: local-storage
provisioner: kubernetes.io/no-provisioner
volumeBindingMode: WaitForFirstConsumer
EOF
    
    # Apply storage class (if server)
    if [ "${INSTALL_MODE}" = "server" ]; then
        k3s kubectl apply -f /tmp/local-storage-class.yaml
    fi
    
    log "Local storage setup completed"
}

# Main installation function
main() {
    log "Starting K3s installation..."
    
    # Install dependencies
    install_dependencies
    
    # Configure containerd
    configure_containerd
    
    # Install K3s based on mode
    if [ "${INSTALL_MODE}" = "server" ]; then
        install_k3s_server
        configure_kubectl_server
        setup_local_storage
    elif [ "${INSTALL_MODE}" = "agent" ]; then
        install_k3s_agent
    else
        log "Error: Invalid install mode. Use 'server' or 'agent'"
        exit 1
    fi
    
    # Install tools (only on server)
    if [ "${INSTALL_MODE}" = "server" ]; then
        install_tools
    fi
    
    log "K3s installation completed successfully!"
    
    # Display cluster information
    if [ "${INSTALL_MODE}" = "server" ]; then
        log "Cluster information:"
        echo "  Node name: ${NODE_NAME}"
        echo "  Node IP: ${NODE_IP}"
        echo "  Cluster CIDR: ${CLUSTER_CIDR}"
        echo "  Service CIDR: ${SERVICE_CIDR}"
        echo "  K3s config: /etc/rancher/k3s/config.yaml"
        echo "  Kubeconfig: /etc/rancher/k3s/k3s.yaml"
        echo "  Logs: /var/log/k3s-server.log"
        echo ""
        echo "  Useful commands:"
        echo "    k3s kubectl get nodes"
        echo "    k3s kubectl get pods --all-namespaces"
        echo "    systemctl status k3s-server"
        echo "    journalctl -u k3s-server -f"
    fi
}

# Run main function
main "$@"