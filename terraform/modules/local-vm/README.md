# Local VM Module

Terraform module for creating and managing virtual machines on Proxmox VE for local development environments.

## Features

- **Proxmox VE Integration**: Native support for Proxmox Virtual Environment
- **Cloud-Init Support**: Automated VM provisioning with cloud-init
- **Ubuntu Cloud Images**: Uses official Ubuntu cloud images for quick deployment
- **Docker Pre-installation**: VMs come with Docker and Docker Compose pre-installed
- **SSH Key Management**: Secure SSH access with public key authentication
- **Network Configuration**: Support for static IPs and VLAN tagging
- **Backup Integration**: Optional VM backup scheduling
- **QEMU Agent**: Enhanced VM management and monitoring

## Requirements

- Terraform >= 1.0
- Proxmox VE >= 7.0
- Proxmox provider credentials configured
- SSH public key for VM access

## Usage

```hcl
module "dev_vm" {
  source = "../modules/local-vm"
  
  vm_name    = "devops-dev"
  vm_count   = 2
  node_name  = "pve-01"
  
  cores      = 4
  memory     = 8192  # 8GB
  disk_size  = "50G"
  
  ssh_user   = "ubuntu"
  ssh_key    = file("~/.ssh/id_rsa.pub")
  
  ip_config = {
    ipv4_address = "192.168.1.100/24"
    ipv4_gateway = "192.168.1.1"
    dns_server   = "8.8.8.8"
  }
  
  network_bridge = "vmbr0"
  vlan_id        = 100
  
  enable_backup  = true
  backup_schedule = "0 2 * * *"
  
  tags = {
    Environment = "development"
    Project     = "devops"
    Team        = "platform"
  }
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| proxmox | >= 0.46.0 |
| null | >= 3.0 |

## Providers

| Name | Version |
|------|---------|
| proxmox | >= 0.46.0 |
| null | >= 3.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| vm_name | Name of the virtual machine | `string` | `"devops-vm"` | no |
| vm_count | Number of VMs to create | `number` | `1` | no |
| node_name | Proxmox node name | `string` | `"pve"` | no |
| vm_id | Starting VM ID | `number` | `900` | no |
| cores | Number of CPU cores | `number` | `2` | no |
| sockets | Number of CPU sockets | `number` | `1` | no |
| memory | Memory size in MB | `number` | `4096` | no |
| disk_size | Disk size in GB | `string` | `"20G"` | no |
| storage_pool | Proxmox storage pool name | `string` | `"local-lvm"` | no |
| network_bridge | Network bridge interface | `string` | `"vmbr0"` | no |
| vlan_id | VLAN ID for network isolation | `number` | `null` | no |
| ip_config | IP configuration for cloud-init | `object` | see variables.tf | no |
| ssh_user | SSH username | `string` | `"ubuntu"` | no |
| ssh_key | SSH public key | `string` | n/a | yes |
| iso_image | ISO image name for VM creation | `string` | `"local:iso/ubuntu-22.04-server-cloudimg-amd64.img"` | no |
| cloud_init_user_data | Cloud-init user data script | `string` | see variables.tf | no |
| enable_qemu_agent | Enable QEMU guest agent | `bool` | `true` | no |
| enable_backup | Enable VM backup | `bool` | `true` | no |
| backup_schedule | Backup schedule in cron format | `string` | `"0 2 * * *"` | no |
| tags | Tags to apply to resources | `map(string)` | see variables.tf | no |

## Outputs

| Name | Description |
|------|-------------|
| vm_ids | IDs of the created VMs |
| vm_names | Names of the created VMs |
| vm_ips | IP addresses of the created VMs |
| vm_mac_addresses | MAC addresses of the created VMs |
| ssh_connection_strings | SSH connection strings for the VMs |
| proxmox_console_urls | Proxmox console URLs for the VMs |
| cloud_config_file_id | ID of the cloud-config file |
| iso_image_file_id | ID of the ISO image file |

## Cloud-Init Configuration

The module uses cloud-init for automated VM provisioning. The default configuration includes:

- Package updates and upgrades
- Docker and Docker Compose installation
- Docker service enablement and startup
- User addition to docker group

You can customize the cloud-init configuration by providing your own `cloud_init_user_data`:

```hcl
cloud_init_user_data = <<-EOF
  #cloud-config
  package_update: true
  package_upgrade: true
  packages:
    - curl
    - wget
    - git
    - docker.io
    - docker-compose
    - nginx
    - nodejs
    - npm
  runcmd:
    - systemctl enable docker
    - systemctl start docker
    - usermod -aG docker ubuntu
    - systemctl enable nginx
    - systemctl start nginx
  EOF
```

## Network Configuration

### DHCP Configuration (Default)
```hcl
ip_config = {
  ipv4_address = "dhcp"
  ipv4_gateway = ""
  dns_server   = "8.8.8.8"
}
```

### Static IP Configuration
```hcl
ip_config = {
  ipv4_address = "192.168.1.100/24"
  ipv4_gateway = "192.168.1.1"
  dns_server   = "8.8.8.8"
}
```

### VLAN Configuration
```hcl
vlan_id = 100
network_bridge = "vmbr0"
```

## Backup Configuration

When `enable_backup` is set to `true`, the module prepares VMs for backup scheduling. The backup schedule follows cron format:

- `"0 2 * * *"` - Daily at 2 AM
- `"0 0 * * 0"` - Weekly on Sunday at midnight
- `"0 0 1 * *"` - Monthly on the 1st at midnight

## Security Considerations

- **SSH Keys**: Always use SSH keys instead of passwords
- **Network Isolation**: Use VLANs to isolate VM networks
- **Regular Updates**: Cloud-init ensures packages are updated on first boot
- **Firewall**: Consider implementing firewall rules at the Proxmox level
- **Backup Encryption**: Enable backup encryption for sensitive data

## Troubleshooting

### VM Creation Fails
- Check Proxmox node name and storage pool availability
- Verify VM ID range doesn't conflict with existing VMs
- Ensure sufficient resources (CPU, memory, storage) on the node

### Cloud-Init Not Working
- Verify the cloud image URL is accessible
- Check Proxmox storage has enough space for the image
- Review cloud-init logs in `/var/log/cloud-init.log`

### SSH Connection Issues
- Ensure SSH key is properly formatted
- Check network connectivity and firewall rules
- Verify VM has obtained correct IP address

### QEMU Agent Issues
- Ensure QEMU agent is installed in the VM
- Check Proxmox firewall allows QEMU agent communication
- Verify QEMU agent service is running in the VM

## Examples

### Development Environment
```hcl
module "dev_environment" {
  source = "../modules/local-vm"
  
  vm_name    = "dev-environment"
  vm_count   = 1
  cores      = 2
  memory     = 4096
  disk_size  = "30G"
  ssh_key    = file("~/.ssh/id_rsa.pub")
}
```

### Kubernetes Cluster
```hcl
module "k8s_cluster" {
  source = "../modules/local-vm"
  
  vm_name    = "k8s-node"
  vm_count   = 3
  cores      = 4
  memory     = 8192
  disk_size  = "50G"
  
  cloud_init_user_data = <<-EOF
    #cloud-config
    package_update: true
    package_upgrade: true
    packages:
      - curl
      - wget
      - git
      - docker.io
      - docker-compose
      - apt-transport-https
      - ca-certificates
      - curl
      - software-properties-common
    runcmd:
      - systemctl enable docker
      - systemctl start docker
      - usermod -aG docker ubuntu
      - curl -s https://packages.cloud.google.com/apt/doc/apt-key.gpg | apt-key add -
      - echo 'deb https://apt.kubernetes.io/ kubernetes-xenial main' | tee /etc/apt/sources.list.d/kubernetes.list
      - apt-get update
      - apt-get install -y kubelet kubeadm kubectl
      - systemctl enable kubelet
    EOF
  
  ssh_key = file("~/.ssh/id_rsa.pub")
}
```

### Production-Like Environment
```hcl
module "prod_like" {
  source = "../modules/local-vm"
  
  vm_name    = "prod-like"
  vm_count   = 2
  cores      = 8
  memory     = 16384  # 16GB
  disk_size  = "100G"
  
  ip_config = {
    ipv4_address = "192.168.10.10/24"
    ipv4_gateway = "192.168.10.1"
    dns_server   = "192.168.10.1"
  }
  
  vlan_id        = 200
  network_bridge = "vmbr1"
  enable_backup  = true
  backup_schedule = "0 1 * * *"
  
  tags = {
    Environment = "production-like"
    Project     = "testing"
    Critical    = "true"
  }
  
  ssh_key = file("~/.ssh/id_rsa.pub")
}
```