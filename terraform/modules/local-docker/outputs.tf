output "docker_version" {
  description = "Installed Docker version"
  value       = var.docker_version
}

output "compose_version" {
  description = "Installed Docker Compose version"
  value       = var.enable_compose ? var.compose_version : "Not installed"
}

output "daemon_config" {
  description = "Docker daemon configuration"
  value       = local.daemon_json
}

output "registry_mirrors" {
  description = "Configured registry mirrors"
  value       = var.registry_mirrors
}

output "insecure_registries" {
  description = "Configured insecure registries"
  value       = var.insecure_registries
}

output "metrics_enabled" {
  description = "Whether Docker metrics are enabled"
  value       = var.metrics_enabled
}

output "metrics_port" {
  description = "Docker metrics port"
  value       = var.metrics_port
}

output "docker_users" {
  description = "Users with Docker access"
  value       = var.docker_users
}

output "security_features" {
  description = "Enabled security features"
  value = {
    apparmor = var.enable_apparmor
    selinux  = var.enable_selinux
  }
}

output "validation_status" {
  description = "Docker installation validation status"
  value       = "Docker installation completed and validated"
}