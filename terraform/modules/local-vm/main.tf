resource "proxmox_virtual_environment_vm" "vm" {
  count       = var.vm_count
  name        = "${var.vm_name}-${count.index + 1}"
  description = "DevOps VM managed by Terraform"
  
  node_name = var.node_name
  vm_id     = var.vm_id + count.index

  cpu {
    cores   = var.cores
    sockets = var.sockets
    type    = "host"
  }

  memory {
    dedicated = var.memory
  }

  disk {
    datastore_id = var.storage_pool
    file_id      = proxmox_virtual_environment_download_file.cloud_image.id
    interface    = "virtio"
    discard      = "on"
    size         = var.disk_size
    ssd          = true
  }

  network_device {
    bridge = var.network_bridge
    vlan_id = var.vlan_id
    model  = "virtio"
  }

  operating_system {
    type = "l26"
  }

  initialization {
    datastore_id = var.storage_pool
    
    user_account {
      username = var.ssh_user
      keys     = [trimspace(var.ssh_key)]
    }
    
    dns {
      server = var.ip_config.dns_server
    }
    
    ip_config {
      ipv4 {
        address = var.ip_config.ipv4_address
        gateway = var.ip_config.ipv4_gateway
      }
    }
    
    user_data_file_id = proxmox_virtual_environment_file.cloud_config.id
  }

  keyboard_layout = "en-us"
  
  qemu_agent {
    enabled = var.enable_qemu_agent
    timeout = "3m"
  }

  tags = [
    for key, value in var.tags :
    "${key}=${value}"
  ]

  lifecycle {
    ignore_changes = [
      disk[0].file_id,
    ]
  }
}

resource "proxmox_virtual_environment_download_file" "cloud_image" {
  content_type = "iso"
  datastore_id   = var.storage_pool
  node_name      = var.node_name
  url            = "https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img"
  overwrite      = false
  
  lifecycle {
    prevent_destroy = true
  }
}

resource "proxmox_virtual_environment_file" "cloud_config" {
  content_type = "snippets"
  datastore_id = var.storage_pool
  node_name    = var.node_name
  source_raw {
    data = var.cloud_init_user_data
    file_name = "user-data-${var.vm_name}.yaml"
  }
}

resource "null_resource" "wait_for_vm" {
  count = var.vm_count
  
  depends_on = [proxmox_virtual_environment_vm.vm]
  
  provisioner "local-exec" {
    command = <<-EOT
      echo "Waiting for VM ${proxmox_virtual_environment_vm.vm[count.index].name} to be ready..."
      sleep 60
      
      # Wait for SSH to be available
      timeout 300 bash -c 'until ssh -o StrictHostKeyChecking=no -o ConnectTimeout=5 ${var.ssh_user}@${proxmox_virtual_environment_vm.vm[count.index].ipv4_addresses[0][0]} "echo VM is ready"; do sleep 10; done' || exit 1
      
      echo "VM ${proxmox_virtual_environment_vm.vm[count.index].name} is ready!"
    EOT
  }
  
  triggers = {
    vm_id = proxmox_virtual_environment_vm.vm[count.index].id
  }
}