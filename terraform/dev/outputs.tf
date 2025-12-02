# Development Environment Outputs

output "cluster_name" {
  description = "Name of the created cluster"
  value       = module.k3s_cluster.cluster_name
}

output "kubeconfig_path" {
  description = "Path to the kubeconfig file"
  value       = module.k3s_cluster.kubeconfig_path
}

output "cluster_endpoint" {
  description = "K3s cluster endpoint"
  value       = module.k3s_cluster.cluster_endpoint
}

output "network_cidr" {
  description = "Network CIDR used by the cluster"
  value       = module.k3s_cluster.network_cidr
}

output "service_cidr" {
  description = "Service CIDR used by the cluster"
  value       = module.k3s_cluster.service_cidr
}

output "docker_infra_enabled" {
  description = "Whether Docker infrastructure was enabled"
  value       = var.enable_docker_infra
}

output "vm_infra_enabled" {
  description = "Whether VM infrastructure was enabled"
  value       = var.enable_vm_infra
}