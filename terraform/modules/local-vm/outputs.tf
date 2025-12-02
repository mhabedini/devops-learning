output "vm_ids" {
  description = "IDs of the created VMs"
  value       = proxmox_virtual_environment_vm.vm[*].id
}

output "vm_names" {
  description = "Names of the created VMs"
  value       = proxmox_virtual_environment_vm.vm[*].name
}

output "vm_ips" {
  description = "IP addresses of the created VMs"
  value       = proxmox_virtual_environment_vm.vm[*].ipv4_addresses[0][0]
}

output "vm_mac_addresses" {
  description = "MAC addresses of the created VMs"
  value       = proxmox_virtual_environment_vm.vm[*].mac_addresses[0][0]
}

output "ssh_connection_strings" {
  description = "SSH connection strings for the VMs"
  value = [
    for i in range(var.vm_count) :
    "ssh ${var.ssh_user}@${proxmox_virtual_environment_vm.vm[i].ipv4_addresses[0][0]}"
  ]
}

output "proxmox_console_urls" {
  description = "Proxmox console URLs for the VMs"
  value = [
    for i in range(var.vm_count) :
    "https://${var.node_name}:8006/?console=kvm&vmid=${proxmox_virtual_environment_vm.vm[i].vm_id}&vmname=${proxmox_virtual_environment_vm.vm[i].name}&node=${var.node_name}"
  ]
}

output "cloud_config_file_id" {
  description = "ID of the cloud-config file"
  value       = proxmox_virtual_environment_file.cloud_config.id
}

output "iso_image_file_id" {
  description = "ID of the ISO image file"
  value       = proxmox_virtual_environment_download_file.cloud_image.id
}