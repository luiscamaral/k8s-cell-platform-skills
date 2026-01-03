# Terraform Patterns

Patterns and conventions used in the Kubernetes Cell Platform L0 infrastructure.

## Directory Structure

```
l0_infrastructure/terraform/
├── modules/           # Reusable modules
│   ├── talos-cluster/
│   └── ...
└── providers/
    └── proxmox/       # Active provider
        ├── main.tf
        ├── variables.tf
        ├── outputs.tf
        ├── versions.tf
        └── terraform.tfvars  # Contains secrets
```

## Common Commands

```bash
cd l0_infrastructure/terraform/providers/proxmox

# Initialize
terraform init

# Plan changes
terraform plan -out=tfplan

# Apply changes
terraform apply tfplan

# Show state
terraform show
terraform state list

# Destroy (CAUTION)
terraform destroy
```

## State Management

- **Backend**: Local (for homelab)
- **State file**: `terraform.tfstate`
- **Encryption**: Recommended for production

```bash
# View specific resource
terraform state show module.talos_cluster.proxmox_virtual_environment_vm.control_plane[0]

# Move resource
terraform state mv <source> <destination>

# Remove from state (doesn't delete resource)
terraform state rm <resource>
```

## Variable Patterns

### Required Variables

```hcl
variable "proxmox_endpoint" {
  description = "Proxmox API endpoint"
  type        = string
}

variable "cluster_name" {
  description = "Name of the Talos cluster"
  type        = string
  default     = "talos-cluster"
}
```

### Sensitive Variables

```hcl
variable "proxmox_token" {
  description = "Proxmox API token"
  type        = string
  sensitive   = true
}
```

## Output Patterns

```hcl
output "kubeconfig" {
  description = "Kubeconfig for cluster access"
  value       = module.talos_cluster.kubeconfig
  sensitive   = true
}

output "control_plane_ips" {
  description = "Control plane node IPs"
  value       = module.talos_cluster.control_plane_ips
}
```

## Module Usage

```hcl
module "talos_cluster" {
  source = "../../modules/talos-cluster"

  cluster_name       = var.cluster_name
  control_plane_count = 3
  worker_count       = 3

  # Network
  node_network       = "10.0.0.0/24"
  pod_cidr           = "10.244.0.0/16"
  service_cidr       = "10.96.0.0/16"
}
```

## Provider Configuration

### Proxmox

```hcl
provider "proxmox" {
  endpoint = var.proxmox_endpoint
  username = var.proxmox_username
  password = var.proxmox_password
  insecure = true  # For self-signed certs
}
```

### Talos

```hcl
provider "talos" {}
```

## Best Practices

1. **Never commit secrets** - Use tfvars or environment variables
2. **Plan before apply** - Always review changes
3. **Use modules** - Keep provider configs DRY
4. **Tag resources** - For cost tracking and organization
5. **Lock versions** - Pin provider versions in versions.tf
