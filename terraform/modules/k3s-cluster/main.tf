# K3s Cluster Module
# This module creates a local K3s cluster for development/testing

terraform {
  required_version = ">= 1.0"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
    null = {
      source  = "hashicorp/null"
      version = "~> 3.2"
    }
  }
}

variable "cluster_name" {
  description = "Name of the K3s cluster"
  type        = string
  default     = "dev-cluster"
}

variable "k3s_version" {
  description = "K3s version to install"
  type        = string
  default     = "v1.28.5+k3s1"
}

variable "node_count" {
  description = "Number of worker nodes"
  type        = number
  default     = 1
}

variable "network_cidr" {
  description = "Network CIDR for the cluster"
  type        = string
  default     = "10.42.0.0/16"
}

variable "service_cidr" {
  description = "Service CIDR for the cluster"
  type        = string
  default     = "10.43.0.0/16"
}

resource "local_file" "k3s_install_script" {
  filename = "${path.module}/install-k3s.sh"
  content  = templatefile("${path.module}/templates/install-k3s.sh.tpl", {
    cluster_name = var.cluster_name
    k3s_version  = var.k3s_version
    network_cidr = var.network_cidr
    service_cidr = var.service_cidr
  })
  
  provisioner "local-exec" {
    command = "chmod +x ${self.filename}"
  }
}

resource "local_file" "k3s_config_file" {
  filename = "${path.module}/k3s-config.yaml"
  content  = templatefile("${path.module}/templates/k3s-config.yaml.tpl", {
    cluster_name = var.cluster_name
    k3s_version  = var.k3s_version
    network_cidr = var.network_cidr
    service_cidr = var.service_cidr
  })
}

resource "local_file" "k3s_uninstall_script" {
  filename = "${path.module}/uninstall-k3s.sh"
  content  = templatefile("${path.module}/templates/uninstall-k3s.sh.tpl", {
    cluster_name = var.cluster_name
    k3s_version  = var.k3s_version
    network_cidr = var.network_cidr
    service_cidr = var.service_cidr
  })
  
  provisioner "local-exec" {
    command = "chmod +x ${self.filename}"
  }
}

resource "local_file" "k3s_validate_script" {
  filename = "${path.module}/validate-cluster.sh"
  content  = templatefile("${path.module}/templates/validate-cluster.sh.tpl", {
    cluster_name = var.cluster_name
    k3s_version  = var.k3s_version
    network_cidr = var.network_cidr
    service_cidr = var.service_cidr
  })
  
  provisioner "local-exec" {
    command = "chmod +x ${self.filename}"
  }
}

resource "null_resource" "install_k3s" {
  depends_on = [local_file.k3s_install_script]
  
  provisioner "local-exec" {
    command = local_file.k3s_install_script.filename
  }
}

output "kubeconfig_path" {
  description = "Path to the kubeconfig file"
  value       = "${path.module}/kubeconfig"
}

output "cluster_endpoint" {
  description = "K3s cluster endpoint"
  value       = "https://localhost:6443"
}

output "config_file_path" {
  description = "Path to the K3s configuration file"
  value       = local_file.k3s_config_file.filename
}

output "uninstall_script_path" {
  description = "Path to the K3s uninstall script"
  value       = local_file.k3s_uninstall_script.filename
}

output "validate_script_path" {
  description = "Path to the cluster validation script"
  value       = local_file.k3s_validate_script.filename
}