# Development Environment Configuration

cluster_name     = "dev-cluster"
k3s_version      = "v1.28.5+k3s1"
node_count       = 1
network_cidr     = "10.42.0.0/16"
service_cidr     = "10.43.0.0/16"

# Docker infrastructure (set to true to enable)
enable_docker_infra = false
docker_network_name = "dev-network"
docker_subnet       = "172.20.0.0/16"

# VM infrastructure (set to true to enable)
enable_vm_infra = false
vm_count        = 2
vm_memory       = 2048
vm_cpu_cores    = 2