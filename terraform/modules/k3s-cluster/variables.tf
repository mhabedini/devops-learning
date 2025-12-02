# K3s Cluster Variables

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

variable "install_path" {
  description = "Path where K3s will be installed"
  type        = string
  default     = "/usr/local/bin"
}

variable "data_dir" {
  description = "K3s data directory"
  type        = string
  default     = "/var/lib/rancher/k3s"
}