# Terraform Infrastructure

This directory contains Terraform modules and configurations for creating infrastructure components.

## Structure

```
terraform/
├── modules/              # Reusable Terraform modules
│   ├── k3s-cluster/     # K3s cluster creation module
│   ├── local-docker/    # Local Docker infrastructure
│   └── local-vm/        # Local VM infrastructure (libvirt)
└── dev/                 # Development environment configuration
```

## Modules

### k3s-cluster
Creates a local K3s cluster for development and testing.

**Usage:**
```hcl
module "k3s_cluster" {
  source = "../modules/k3s-cluster"
  
  cluster_name = "my-cluster"
  k3s_version  = "v1.28.5+k3s1"
  node_count   = 1
}
```

**Outputs:**
- `kubeconfig_path`: Path to the kubeconfig file
- `cluster_endpoint`: K3s cluster endpoint
- `cluster_name`: Name of the cluster

### local-docker
Creates Docker infrastructure (networks, volumes, etc.)

### local-vm
Creates local VMs using libvirt for testing

## Development Environment

The `dev/` directory contains the main Terraform configuration for the development environment.

**To deploy:**
```bash
cd terraform/dev
terraform init
terraform plan
terraform apply
```

**To destroy:**
```bash
cd terraform/dev
terraform destroy
```