variable "docker_version" {
  description = "Docker version to install"
  type        = string
  default     = "24.0.7"
}

variable "enable_compose" {
  description = "Enable Docker Compose installation"
  type        = bool
  default     = true
}

variable "compose_version" {
  description = "Docker Compose version to install"
  type        = string
  default     = "2.23.3"
}

variable "docker_users" {
  description = "Users to add to docker group"
  type        = list(string)
  default     = ["ubuntu", "vagrant"]
}

variable "registry_mirrors" {
  description = "Docker registry mirrors for faster pulls"
  type        = list(string)
  default = [
    "https://mirror.gcr.io",
    "https://dockerhub.azurecr.io"
  ]
}

variable "insecure_registries" {
  description = "Insecure registries for local development"
  type        = list(string)
  default = [
    "localhost:5000",
    "127.0.0.1:5000"
  ]
}

variable "max_concurrent_downloads" {
  description = "Maximum concurrent downloads"
  type        = number
  default     = 3
}

variable "log_driver" {
  description = "Docker log driver"
  type        = string
  default     = "json-file"
}

variable "log_max_size" {
  description = "Maximum log file size"
  type        = string
  default     = "10m"
}

variable "log_max_file" {
  description = "Maximum number of log files"
  type        = number
  default     = 3
}

variable "storage_driver" {
  description = "Docker storage driver"
  type        = string
  default     = "overlay2"
}

variable "live_restore" {
  description = "Enable live restore"
  type        = bool
  default     = true
}

variable "userland_proxy" {
  description = "Enable userland proxy"
  type        = bool
  default     = false
}

variable "iptables" {
  description = "Enable iptables"
  type        = bool
  default     = true
}

variable "ipv6" {
  description = "Enable IPv6"
  type        = bool
  default     = true
}

variable "experimental_features" {
  description = "Enable experimental features"
  type        = bool
  default     = false
}

variable "metrics_enabled" {
  description = "Enable Docker metrics"
  type        = bool
  default     = true
}

variable "metrics_port" {
  description = "Docker metrics port"
  type        = string
  default     = "9323"
}

variable "daemon_json_extra" {
  description = "Additional daemon.json configuration"
  type        = map(string)
  default     = {}
}

variable "install_script_url" {
  description = "Docker installation script URL"
  type        = string
  default     = "https://get.docker.com"
}

variable "enable_apparmor" {
  description = "Enable AppArmor profile"
  type        = bool
  default     = true
}

variable "enable_selinux" {
  description = "Enable SELinux"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default = {
    Environment = "dev"
    Project     = "docker-setup"
    ManagedBy   = "terraform"
  }
}