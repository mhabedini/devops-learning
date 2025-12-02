# Development Environment Variables

variable "cluster_name" {
  description = "Name of the development cluster"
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

# Docker infrastructure variables
variable "enable_docker_infra" {
  description = "Enable Docker infrastructure creation"
  type        = bool
  default     = false
}

variable "docker_network_name" {
  description = "Name of the Docker network"
  type        = string
  default     = "dev-network"
}

variable "docker_subnet" {
  description = "Docker network subnet"
  type        = string
  default     = "172.20.0.0/16"
}

# VM infrastructure variables
variable "enable_vm_infra" {
  description = "Enable VM infrastructure creation"
  type        = bool
  default     = false
}

variable "vm_count" {
  description = "Number of VMs to create"
  type        = number
  default     = 2
}

variable "vm_memory" {
  description = "Memory per VM in MB"
  type        = number
  default     = 2048
}

variable "vm_cpu_cores" {
  description = "CPU cores per VM"
  type        = number
  default     = 2
}