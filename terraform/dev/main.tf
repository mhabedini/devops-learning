# Development Environment - Main Terraform Configuration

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

# Configure providers
provider "local" {}
provider "null" {}

# Create K3s cluster
module "k3s_cluster" {
  source = "../modules/k3s-cluster"
  
  cluster_name = var.cluster_name
  k3s_version  = var.k3s_version
  node_count   = var.node_count
  network_cidr = var.network_cidr
  service_cidr = var.service_cidr
}

# Create local Docker infrastructure (optional)
module "local_docker" {
  count  = var.enable_docker_infra ? 1 : 0
  source = "../modules/local-docker"
  
  docker_network_name = var.docker_network_name
  docker_subnet       = var.docker_subnet
}

# Create local VMs (optional)
module "local_vm" {
  count  = var.enable_vm_infra ? 1 : 0
  source = "../modules/local-vm"
  
  vm_count     = var.vm_count
  vm_memory    = var.vm_memory
  vm_cpu_cores = var.vm_cpu_cores
}