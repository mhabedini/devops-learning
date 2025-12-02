# K3s Cluster Outputs

output "kubeconfig_path" {
  description = "Path to the kubeconfig file"
  value       = "${path.module}/kubeconfig"
}

output "cluster_endpoint" {
  description = "K3s cluster endpoint"
  value       = "https://localhost:6443"
}

output "cluster_name" {
  description = "Name of the K3s cluster"
  value       = var.cluster_name
}

output "k3s_version" {
  description = "Installed K3s version"
  value       = var.k3s_version
}

output "network_cidr" {
  description = "Network CIDR used by the cluster"
  value       = var.network_cidr
}

output "service_cidr" {
  description = "Service CIDR used by the cluster"
  value       = var.service_cidr
}

output "config_file_path" {
  description = "Path to the K3s configuration file"
  value       = "${path.module}/k3s-config.yaml"
}

output "uninstall_script_path" {
  description = "Path to the K3s uninstall script"
  value       = "${path.module}/uninstall-k3s.sh"
}

output "validate_script_path" {
  description = "Path to the cluster validation script"
  value       = "${path.module}/validate-cluster.sh"
}