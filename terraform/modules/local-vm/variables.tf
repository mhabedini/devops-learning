variable "vm_name" {
  description = "Name of the virtual machine"
  type        = string
  default     = "devops-vm"
}

variable "vm_count" {
  description = "Number of VMs to create"
  type        = number
  default     = 1
}

variable "node_name" {
  description = "Proxmox node name"
  type        = string
  default     = "pve"
}

variable "vm_id" {
  description = "Starting VM ID"
  type        = number
  default     = 900
}

variable "cores" {
  description = "Number of CPU cores"
  type        = number
  default     = 2
}

variable "sockets" {
  description = "Number of CPU sockets"
  type        = number
  default     = 1
}

variable "memory" {
  description = "Memory size in MB"
  type        = number
  default     = 4096
}

variable "disk_size" {
  description = "Disk size in GB"
  type        = string
  default     = "20G"
}

variable "storage_pool" {
  description = "Proxmox storage pool name"
  type        = string
  default     = "local-lvm"
}

variable "network_bridge" {
  description = "Network bridge interface"
  type        = string
  default     = "vmbr0"
}

variable "vlan_id" {
  description = "VLAN ID for network isolation"
  type        = number
  default     = null
}

variable "ip_config" {
  description = "IP configuration for cloud-init"
  type = object({
    ipv4_address = string
    ipv4_gateway = string
    dns_server   = string
  })
  default = {
    ipv4_address = "dhcp"
    ipv4_gateway = ""
    dns_server   = "8.8.8.8"
  }
}

variable "ssh_user" {
  description = "SSH username"
  type        = string
  default     = "ubuntu"
}

variable "ssh_key" {
  description = "SSH public key"
  type        = string
  sensitive   = true
}

variable "iso_image" {
  description = "ISO image name for VM creation"
  type        = string
  default     = "local:iso/ubuntu-22.04-server-cloudimg-amd64.img"
}

variable "cloud_init_user_data" {
  description = "Cloud-init user data script"
  type        = string
  default     = <<-EOF
    #cloud-config
    package_update: true
    package_upgrade: true
    packages:
      - curl
      - wget
      - git
      - docker.io
      - docker-compose
    runcmd:
      - systemctl enable docker
      - systemctl start docker
      - usermod -aG docker ubuntu
    EOF
}

variable "enable_qemu_agent" {
  description = "Enable QEMU guest agent"
  type        = bool
  default     = true
}

variable "enable_backup" {
  description = "Enable VM backup"
  type        = bool
  default     = true
}

variable "backup_schedule" {
  description = "Backup schedule in cron format"
  type        = string
  default     = "0 2 * * *"
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default = {
    Environment = "dev"
    Project     = "devops"
    ManagedBy   = "terraform"
  }
}