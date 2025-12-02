locals {
  daemon_json = jsonencode(merge({
    registry-mirrors     = var.registry_mirrors
    insecure-registries  = var.insecure_registries
    max-concurrent-downloads = var.max_concurrent_downloads
    log-driver           = var.log_driver
    log-opts = {
      "max-size" = var.log_max_size
      "max-file" = tostring(var.log_max_file)
    }
    storage-driver       = var.storage_driver
    live-restore         = var.live_restore
    userland-proxy       = var.userland_proxy
    iptables             = var.iptables
    ipv6                 = var.ipv6
    experimental         = var.experimental_features
    metrics-addr         = var.metrics_enabled ? "0.0.0.0:${var.metrics_port}" : ""
  }, var.daemon_json_extra))
  
  docker_config_dir = "/etc/docker"
  docker_daemon_json = "${local.docker_config_dir}/daemon.json"
}

resource "null_resource" "docker_install" {
  triggers = {
    docker_version = var.docker_version
    always_update  = timestamp()
  }

  provisioner "remote-exec" {
    inline = [
      "set -e",
      "echo 'Installing Docker ${var.docker_version}...'",
      "curl -fsSL ${var.install_script_url} | sh -s -- --version ${var.docker_version}",
      "sudo systemctl enable docker",
      "sudo systemctl start docker",
      "echo 'Docker installation completed!'"
    ]
  }
}

resource "null_resource" "docker_compose_install" {
  count = var.enable_compose ? 1 : 0

  triggers = {
    compose_version = var.compose_version
    always_update   = timestamp()
  }

  provisioner "remote-exec" {
    inline = [
      "set -e",
      "echo 'Installing Docker Compose ${var.compose_version}...'",
      "sudo curl -L \"https://github.com/docker/compose/releases/download/v${var.compose_version}/docker-compose-linux-x86_64\" -o /usr/local/bin/docker-compose",
      "sudo chmod +x /usr/local/bin/docker-compose",
      "docker-compose --version",
      "echo 'Docker Compose installation completed!'"
    ]
  }

  depends_on = [null_resource.docker_install]
}

resource "null_resource" "docker_config" {
  triggers = {
    daemon_json = local.daemon_json
    always_update = timestamp()
  }

  provisioner "remote-exec" {
    inline = [
      "set -e",
      "echo 'Configuring Docker daemon...'",
      "sudo mkdir -p ${local.docker_config_dir}",
      "echo '${local.daemon_json}' | sudo tee ${local.docker_daemon_json}",
      "sudo systemctl daemon-reload",
      "sudo systemctl restart docker",
      "echo 'Docker configuration completed!'"
    ]
  }

  depends_on = [null_resource.docker_install]
}

resource "null_resource" "docker_users" {
  triggers = {
    users = join(",", var.docker_users)
    always_update = timestamp()
  }

  provisioner "remote-exec" {
    inline = concat(
      ["set -e"],
      [for user in var.docker_users : "sudo usermod -aG docker ${user}"],
      ["echo 'Docker users configured!'"]
    )
  }

  depends_on = [null_resource.docker_install]
}

resource "null_resource" "docker_security" {
  triggers = {
    apparmor = var.enable_apparmor
    selinux  = var.enable_selinux
    always_update = timestamp()
  }

  provisioner "remote-exec" {
    inline = concat(
      ["set -e"],
      var.enable_apparmor ? [
        "echo 'Configuring AppArmor for Docker...'",
        "sudo apt-get update -qq",
        "sudo apt-get install -y apparmor apparmor-utils",
        "sudo systemctl enable apparmor",
        "sudo systemctl start apparmor"
      ] : [],
      var.enable_selinux ? [
        "echo 'Configuring SELinux for Docker...'",
        "sudo apt-get update -qq",
        "sudo apt-get install -y selinux-utils",
        "sudo setenforce 1"
      ] : [],
      ["echo 'Docker security configuration completed!'"]
    )
  }

  depends_on = [null_resource.docker_install]
}

resource "null_resource" "docker_validation" {
  triggers = {
    always_update = timestamp()
  }

  provisioner "remote-exec" {
    inline = [
      "set -e",
      "echo 'Validating Docker installation...'",
      "docker --version",
      "docker info",
      "docker run --rm hello-world",
      var.enable_compose ? "docker-compose --version" : "echo 'Docker Compose not installed'",
      "echo 'Docker validation completed!'"
    ]
  }

  depends_on = [
    null_resource.docker_install,
    null_resource.docker_config,
    null_resource.docker_users,
    null_resource.docker_security
  ]
}