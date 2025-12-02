# Local Docker Module

This module sets up Docker Engine for local development environments.

## Features

- Docker Engine installation
- Docker Compose setup
- Registry mirror configuration
- Security hardening
- User permissions setup

## Usage

```hcl
module "local_docker" {
  source = "../modules/local-docker"
  
  docker_version     = "24.0.7"
  enable_compose     = true
  registry_mirrors   = ["https://mirror.gcr.io"]
  insecure_registries = ["localhost:5000"]
  
  docker_users = ["ubuntu", "developer"]
}
```

## Requirements

- Ubuntu 20.04+ or compatible Linux distribution
- sudo privileges
- Internet connection for downloading packages

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| docker_version | Docker version to install | string | "24.0.7" | no |
| enable_compose | Enable Docker Compose | bool | true | no |
| registry_mirrors | Docker registry mirrors | list(string) | [] | no |
| insecure_registries | Insecure registries | list(string) | [] | no |
| docker_users | Users to add to docker group | list(string) | [] | no |

## Outputs

| Name | Description |
|------|-------------|
| docker_version | Installed Docker version |
| compose_version | Installed Docker Compose version |
| daemon_json | Docker daemon configuration path |

## Configuration

The module creates a `/etc/docker/daemon.json` configuration file with:
- Registry mirrors for faster pulls
- Insecure registries for local development
- Log rotation settings
- Storage driver configuration
- Security settings

## Security

- Docker daemon configured with security best practices
- User permissions properly managed
- Registry access secured where possible
- Log rotation enabled to prevent disk space issues