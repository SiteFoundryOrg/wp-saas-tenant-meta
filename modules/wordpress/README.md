# WordPress Helm Deployment Module

Terraform module for deploying WordPress using Bitnami Helm chart with tenant-specific configuration for the WordPress SaaS platform.

## Design Philosophy

**⭐ Terraform Purity Principle**

This module follows the principle of **pure infrastructure provisioning**:

- ✅ **Accepts explicit resource values** (CPU, memory, storage, etc.)
- ✅ **No business logic** - no tier checks, no if/else based on customer type
- ✅ **No tier variable** - tier is a business concept, not an infrastructure concept
- ✅ **Control plane calculates** all resource configurations based on business rules
- ✅ **Terraform executes** the infrastructure changes with provided values

```
❌ BAD: Business logic in Terraform
if tier == "pro" { replicas = 3 }

✅ GOOD: Explicit values from control plane
replicas = var.replica_count  # Control plane already calculated this
```

## Features

- 🚀 WordPress deployment using Bitnami Helm chart
- 🔧 Fully templated `values.yaml` with tenant-specific configuration
- 💾 Configurable resource limits (CPU, memory, storage)
- 🌐 Ingress with automatic SSL/TLS via cert-manager
- 🗄️ External database support (MySQL/MariaDB)
- 📧 SMTP configuration for email delivery
- 🔄 Optional Memcached integration for caching
- 📊 Optional Prometheus metrics and ServiceMonitor
- 🔐 Security-focused defaults (NetworkPolicy, SecurityContext)
- 📈 Optional Horizontal Pod Autoscaling (HPA)
- 🛡️ Optional Pod Disruption Budget (PDB)

## Usage

### Basic Example

```hcl
module "wordpress" {
  source = "../modules/wordpress"
  
  # Tenant Identification
  tenant_id   = "2afccad5-69b3-405a-9e0a-9dffa156aa2c"
  environment = "production"
  namespace   = "tenant-2afccad5"
  
  # WordPress Configuration
  wordpress_admin_username = "admin"
  wordpress_admin_password = random_password.wp_admin.result
  wordpress_admin_email    = "admin@example.com"
  wordpress_blog_name      = "My WordPress Site"
  wordpress_scheme         = "https"
  
  # Resource Limits (calculated by control plane)
  replica_count  = 1
  cpu_request    = "100m"
  cpu_limit      = "500m"
  memory_request = "256Mi"
  memory_limit   = "1Gi"
  storage_size   = "10Gi"
  storage_class  = "standard"
  
  # Networking
  primary_domain      = "tenant-abc123.wp-saas.tw"
  ingress_enabled     = true
  ingress_tls_enabled = true
  cert_manager_issuer = "letsencrypt-prod"
  
  # Database Connection
  db_host     = "mysql.default.svc.cluster.local"
  db_port     = 3306
  db_username = "wp_abc123"
  db_password = random_password.db.result
  db_name     = "wp_abc123"
}
```

### Complete Example with All Features

```hcl
module "wordpress_pro" {
  source = "../modules/wordpress"
  
  # Tenant Identification
  tenant_id   = "2afccad5-69b3-405a-9e0a-9dffa156aa2c"
  environment = "production"
  namespace   = "tenant-2afccad5"
  
  # WordPress Configuration
  wordpress_version        = "6.4.2"
  wordpress_admin_username = "admin"
  wordpress_admin_password = random_password.wp_admin.result
  wordpress_admin_email    = "admin@example.com"
  wordpress_admin_first_name = "John"
  wordpress_admin_last_name  = "Doe"
  wordpress_blog_name      = "Pro WordPress Site"
  wordpress_scheme         = "https"
  
  # Resource Limits (pre-calculated by control plane)
  replica_count  = 2
  cpu_request    = "500m"
  cpu_limit      = "2000m"
  memory_request = "1Gi"
  memory_limit   = "4Gi"
  storage_size   = "50Gi"
  storage_class  = "fast-ssd"
  
  # Features (enabled by control plane based on business logic)
  enable_cache           = true
  multisite_enabled      = true
  multisite_host         = "example.com"
  multisite_network_type = "subdomain"
  
  # Networking
  service_type        = "ClusterIP"
  ingress_enabled     = true
  ingress_class_name  = "nginx"
  primary_domain      = "example.com"
  ingress_tls_enabled = true
  cert_manager_issuer = "letsencrypt-prod"
  
  # Database
  db_host     = "mysql.default.svc.cluster.local"
  db_port     = 3306
  db_username = "wp_pro"
  db_password = random_password.db.result
  db_name     = "wp_pro"
  
  # SMTP
  smtp_host       = "smtp.gmail.com"
  smtp_port       = "587"
  smtp_user       = "noreply@wp-saas.tw"
  smtp_password   = var.smtp_password
  smtp_protocol   = "tls"
  smtp_from_email = "noreply@wp-saas.tw"
  smtp_from_name  = "WordPress SaaS"
  
  # Caching
  memcached_enabled = true
  cache_host        = "memcached.default.svc.cluster.local"
  cache_port        = 11211
  
  # High Availability & Scaling
  pdb_enabled               = true
  autoscaling_enabled       = true
  autoscaling_min_replicas  = 2
  autoscaling_max_replicas  = 5
  autoscaling_target_cpu    = 70
  autoscaling_target_memory = 70
  
  # Monitoring
  metrics_enabled         = true
  service_monitor_enabled = true
  network_policy_enabled  = true
}
```

## Control Plane Integration

The control plane is responsible for:

1. **Calculating resource values** based on business logic (tier, usage, etc.)
2. **Generating tenant-specific configuration**
3. **Calling this Terraform module** with explicit values

### Example: Control Plane Logic (Go)

```go
package infrastructure

type TenantConfig struct {
    TenantID    string
    Tier        string  // Business logic uses tier
    Environment string
    // ... other fields
}

// Control plane calculates resource configuration
func CalculateResourceConfig(tier string) ResourceConfig {
    switch tier {
    case "starter":
        return ResourceConfig{
            ReplicaCount:  1,
            CPURequest:    "100m",
            CPULimit:      "500m",
            MemoryRequest: "256Mi",
            MemoryLimit:   "1Gi",
            StorageSize:   "10Gi",
            StorageClass:  "standard",
            EnableCache:   false,
            // ... other fields
        }
    case "pro":
        return ResourceConfig{
            ReplicaCount:  2,
            CPURequest:    "500m",
            CPULimit:      "2000m",
            MemoryRequest: "1Gi",
            MemoryLimit:   "4Gi",
            StorageSize:   "50Gi",
            StorageClass:  "fast-ssd",
            EnableCache:   true,
            // ... other fields
        }
    // ... other tiers
    }
}

// Generate Terraform variables
func GenerateTerraformVars(tenant TenantConfig) map[string]interface{} {
    resources := CalculateResourceConfig(tenant.Tier)
    
    return map[string]interface{}{
        "tenant_id":   tenant.TenantID,
        "environment": tenant.Environment,
        // No "tier" variable - it's not needed by Terraform
        
        // Pass calculated resource values
        "replica_count":  resources.ReplicaCount,
        "cpu_request":    resources.CPURequest,
        "cpu_limit":      resources.CPULimit,
        "memory_request": resources.MemoryRequest,
        "memory_limit":   resources.MemoryLimit,
        "storage_size":   resources.StorageSize,
        "storage_class":  resources.StorageClass,
        "enable_cache":   resources.EnableCache,
        // ... other calculated values
    }
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5.0 |
| helm | ~> 2.11 |
| kubernetes | ~> 2.23 |

## Providers

| Name | Version |
|------|---------|
| helm | ~> 2.11 |

## Inputs

### Required Inputs

| Name | Type | Description |
|------|------|-------------|
| `tenant_id` | string | Unique tenant identifier (UUID) |
| `namespace` | string | Kubernetes namespace for deployment |
| `wordpress_admin_password` | string | WordPress admin password (sensitive) |
| `wordpress_admin_email` | string | WordPress admin email address |
| `wordpress_blog_name` | string | WordPress blog/site name |
| `primary_domain` | string | Primary domain/hostname for the site |
| `db_host` | string | Database host address |
| `db_username` | string | Database username |
| `db_password` | string | Database password (sensitive) |
| `db_name` | string | Database name |

### Optional Inputs (with defaults)

See [variables.tf](./variables.tf) for complete list of optional inputs and their default values.

## Outputs

| Name | Description |
|------|-------------|
| `release_name` | Helm release name |
| `release_namespace` | Kubernetes namespace |
| `release_status` | Helm release status |
| `wordpress_url` | WordPress site URL |
| `wordpress_admin_url` | WordPress admin URL |
| `tenant_id` | Tenant ID |
| `resource_configuration` | Resource configuration summary |
| `feature_flags` | Enabled features summary |
| `database_connection` | Database connection info (sensitive) |

## Template Variables

For detailed information about all template variables, see [TEMPLATE_VARIABLES.md](./TEMPLATE_VARIABLES.md).

## Files

- `main.tf` - Main Terraform configuration
- `variables.tf` - Input variable definitions
- `outputs.tf` - Output value definitions
- `values.yaml.tpl` - Helm values template
- `TEMPLATE_VARIABLES.md` - Complete template variable documentation
- `README.md` - This file

## Architecture Principles

This module follows the architecture principles defined in [TERRAFORM_ARCHITECTURE.md](../../TERRAFORM_ARCHITECTURE.md):

1. **Terraform Purity** - No business logic, only infrastructure provisioning
2. **Explicit Configuration** - All values are explicitly provided by control plane
3. **State Isolation** - Each tenant has separate Terraform state
4. **Control Plane Responsibility** - Business logic lives in control plane, not Terraform

## Security Considerations

- All sensitive values (passwords, credentials) are marked as `sensitive = true`
- NetworkPolicy is enabled by default for network isolation
- Security contexts follow Kubernetes best practices
- TLS/SSL is enabled by default via cert-manager
- Passwords should be generated with sufficient entropy (use `random_password`)

## Troubleshooting

### Helm Release Failed

Check Helm release status:
```bash
helm list -n <namespace>
helm status wordpress-<tenant-id> -n <namespace>
```

### Pod Not Starting

Check pod logs:
```bash
kubectl logs -n <namespace> -l app.kubernetes.io/instance=wordpress-<tenant-id>
kubectl describe pod -n <namespace> -l app.kubernetes.io/instance=wordpress-<tenant-id>
```

### Database Connection Issues

Verify database credentials and connectivity:
```bash
kubectl exec -n <namespace> <pod-name> -- mysql -h <db_host> -u <db_user> -p<db_password> <db_name>
```

## License

Copyright Broadcom, Inc. All Rights Reserved.
SPDX-License-Identifier: APACHE-2.0

---

**Last Updated:** November 2025  
**Module Version:** 1.0.0

