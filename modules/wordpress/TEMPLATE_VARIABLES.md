# WordPress Helm Chart Template Variables

This document describes all template variables used in `values.yaml.tpl` for the multi-tenant WordPress SaaS platform.

## Overview

The `values.yaml.tpl` file is a template that the control plane renders with tenant-specific values based on:
- **Tenant ID**: Unique identifier for the tenant
- **Resource Configuration**: Pre-calculated resource limits (CPU, memory, storage) by control plane
- **User Preferences**: Custom domains, blog name, admin credentials, etc.

**Important**: This module does NOT contain any tier logic. All resource values are calculated by the control plane based on business logic (tier, usage, etc.) and passed as explicit values to Terraform.

## Template Variable Reference

### Tenant Identification

| Variable | Type | Description | Example |
|----------|------|-------------|---------|
| `tenant_id` | string | Unique tenant identifier (UUID) | `2afccad5-69b3-405a-9e0a-9dffa156aa2c` |
| `environment` | string | Deployment environment | `production`, `staging`, `development` |

### WordPress Configuration

| Variable | Type | Description | Example |
|----------|------|-------------|---------|
| `wordpress_version` | string | WordPress image tag | `latest`, `6.4.2` |
| `wordpress_admin_username` | string | WordPress admin username | `admin` |
| `wordpress_admin_password` | string | WordPress admin password | `SecureP@ssw0rd123!` |
| `wordpress_admin_email` | string | WordPress admin email | `admin@example.com` |
| `wordpress_admin_first_name` | string | Admin first name | `John` |
| `wordpress_admin_last_name` | string | Admin last name | `Doe` |
| `wordpress_blog_name` | string | Blog/site name | `My Awesome Blog` |
| `wordpress_scheme` | string | URL scheme | `http`, `https` |

### Feature Flags

| Variable | Type | Description | Example |
|----------|------|-------------|---------|
| `enable_cache` | bool | Enable W3 Total Cache (calculated by control plane) | `true`, `false` |
| `multisite_enabled` | bool | Enable WordPress Multisite (calculated by control plane) | `true`, `false` |
| `multisite_host` | string | Multisite primary domain | `example.com` |
| `multisite_network_type` | string | Multisite type | `subdomain`, `subdirectory` |

### Resource Limits (Pre-calculated by Control Plane)

**All resource values are calculated by the control plane based on business logic and passed as explicit values.**

| Variable | Type | Description | Example Values |
|----------|------|-------------|----------------|
| `replica_count` | int | Number of pod replicas | `1`, `2`, `3` |
| `cpu_request` | string | CPU request | `100m`, `250m`, `500m`, `1000m` |
| `cpu_limit` | string | CPU limit | `500m`, `1000m`, `2000m`, `4000m` |
| `memory_request` | string | Memory request | `256Mi`, `512Mi`, `1Gi`, `2Gi` |
| `memory_limit` | string | Memory limit | `1Gi`, `2Gi`, `4Gi`, `8Gi` |
| `storage_size` | string | Persistent volume size | `10Gi`, `20Gi`, `50Gi`, `100Gi` |
| `storage_class` | string | Storage class | `standard`, `fast-ssd` |

### Networking

| Variable | Type | Description | Example |
|----------|------|-------------|---------|
| `service_type` | string | Kubernetes service type | `ClusterIP`, `LoadBalancer` |
| `ingress_enabled` | bool | Enable ingress | `true` |
| `ingress_class_name` | string | Ingress class | `nginx`, `traefik` |
| `primary_domain` | string | Primary domain/hostname | `tenant-abc123.wp-saas.tw` |
| `ingress_tls_enabled` | bool | Enable TLS/SSL | `true` |
| `cert_manager_issuer` | string | cert-manager ClusterIssuer | `letsencrypt-prod` |

### Database Configuration

| Variable | Type | Description | Example |
|----------|------|-------------|---------|
| `db_host` | string | Database host | `mysql.default.svc.cluster.local` |
| `db_port` | int | Database port | `3306` |
| `db_username` | string | Database username | `wp_abc123` |
| `db_password` | string | Database password | `SecureDBPass123!` |
| `db_name` | string | Database name | `wp_abc123` |

### SMTP Configuration

| Variable | Type | Description | Example |
|----------|------|-------------|---------|
| `smtp_host` | string | SMTP server host | `smtp.gmail.com` |
| `smtp_port` | string | SMTP server port | `587` |
| `smtp_user` | string | SMTP username | `noreply@wp-saas.tw` |
| `smtp_password` | string | SMTP password | `SmtpPass123!` |
| `smtp_protocol` | string | SMTP protocol | `tls`, `ssl` |
| `smtp_from_email` | string | From email address | `noreply@wp-saas.tw` |
| `smtp_from_name` | string | From name | `WordPress SaaS` |

### Caching (Memcached)

| Variable | Type | Description | Example |
|----------|------|-------------|---------|
| `memcached_enabled` | bool | Enable Memcached | `false` (starter), `true` (growth+) |
| `cache_host` | string | Cache server host | `memcached.default.svc.cluster.local` |
| `cache_port` | int | Cache server port | `11211` |

### High Availability & Scaling

**All HA/scaling values are calculated by the control plane based on business requirements.**

| Variable | Type | Description | Example Values |
|----------|------|-------------|----------------|
| `pdb_enabled` | bool | Enable Pod Disruption Budget | `true`, `false` |
| `autoscaling_enabled` | bool | Enable HPA | `true`, `false` |
| `autoscaling_min_replicas` | int | Min replicas for HPA | `1`, `2`, `3` |
| `autoscaling_max_replicas` | int | Max replicas for HPA | `1`, `5`, `10` |
| `autoscaling_target_cpu` | int | CPU target percentage | `70`, `80` |
| `autoscaling_target_memory` | int | Memory target percentage | `70`, `80` |

### Monitoring & Observability

| Variable | Type | Description | Example Values |
|----------|------|-------------|----------------|
| `metrics_enabled` | bool | Enable Prometheus metrics (calculated by control plane) | `true`, `false` |
| `service_monitor_enabled` | bool | Enable ServiceMonitor (calculated by control plane) | `true`, `false` |
| `network_policy_enabled` | bool | Enable NetworkPolicy | `true`, `false` |

## Example Configuration (Control Plane Calculates These Values)

### Example: Small Configuration

```yaml
# Resource Limits (calculated by control plane)
replica_count: 1
cpu_request: "100m"
cpu_limit: "500m"
memory_request: "256Mi"
memory_limit: "1Gi"
storage_size: "10Gi"
storage_class: "standard"

# Features (calculated by control plane)
enable_cache: false
multisite_enabled: false
memcached_enabled: false
metrics_enabled: false
service_monitor_enabled: false
pdb_enabled: false
autoscaling_enabled: false

# Networking
service_type: "ClusterIP"
ingress_enabled: true
ingress_tls_enabled: true
```

### Example: Medium Configuration

```yaml
# Resource Limits (calculated by control plane)
replica_count: 1
cpu_request: "250m"
cpu_limit: "1000m"
memory_request: "512Mi"
memory_limit: "2Gi"
storage_size: "20Gi"
storage_class: "standard"

# Features (calculated by control plane)
enable_cache: true
multisite_enabled: true
memcached_enabled: true
metrics_enabled: true
service_monitor_enabled: false
pdb_enabled: false
autoscaling_enabled: false

# Networking
service_type: "ClusterIP"
ingress_enabled: true
ingress_tls_enabled: true
```

### Example: Large Configuration with HA

```yaml
# Resource Limits (calculated by control plane)
replica_count: 2
cpu_request: "500m"
cpu_limit: "2000m"
memory_request: "1Gi"
memory_limit: "4Gi"
storage_size: "50Gi"
storage_class: "fast-ssd"

# Features (calculated by control plane)
enable_cache: true
multisite_enabled: true
memcached_enabled: true
metrics_enabled: true
service_monitor_enabled: true
pdb_enabled: true
autoscaling_enabled: true
autoscaling_min_replicas: 2
autoscaling_max_replicas: 5

# Networking
service_type: "ClusterIP"
ingress_enabled: true
ingress_tls_enabled: true
```

### Example: High-Performance Configuration

```yaml
# Resource Limits (calculated by control plane)
replica_count: 3
cpu_request: "1000m"
cpu_limit: "4000m"
memory_request: "2Gi"
memory_limit: "8Gi"
storage_size: "100Gi"
storage_class: "fast-ssd"

# Features (calculated by control plane)
enable_cache: true
multisite_enabled: true
memcached_enabled: true
metrics_enabled: true
service_monitor_enabled: true
pdb_enabled: true
autoscaling_enabled: true
autoscaling_min_replicas: 3
autoscaling_max_replicas: 10

# Networking
service_type: "ClusterIP"
ingress_enabled: true
ingress_tls_enabled: true
```

## Template Rendering Example

### Using Go text/template

```go
package main

import (
    "os"
    "text/template"
)

type WordPressConfig struct {
    // Tenant Identification
    TenantID    string
    Environment string
    
    // WordPress Configuration
    WordPressVersion        string
    WordPressAdminUsername  string
    WordPressAdminPassword  string
    WordPressAdminEmail     string
    WordPressAdminFirstName string
    WordPressAdminLastName  string
    WordPressBlogName       string
    WordPressScheme         string
    
    // Resource Limits
    ReplicaCount  int
    CPURequest    string
    CPULimit      string
    MemoryRequest string
    MemoryLimit   string
    StorageSize   string
    StorageClass  string
    
    // Features
    EnableCache      bool
    MultisiteEnabled bool
    MultisiteHost    string
    MultisiteNetworkType string
    
    // Networking
    ServiceType        string
    IngressEnabled     bool
    IngressClassName   string
    PrimaryDomain      string
    IngressTLSEnabled  bool
    CertManagerIssuer  string
    
    // Database
    DBHost     string
    DBPort     int
    DBUsername string
    DBPassword string
    DBName     string
    
    // SMTP
    SMTPHost      string
    SMTPPort      string
    SMTPUser      string
    SMTPPassword  string
    SMTPProtocol  string
    SMTPFromEmail string
    SMTPFromName  string
    
    // Caching
    MemcachedEnabled bool
    CacheHost        string
    CachePort        int
    
    // HA & Scaling
    PDBEnabled              bool
    AutoscalingEnabled      bool
    AutoscalingMinReplicas  int
    AutoscalingMaxReplicas  int
    AutoscalingTargetCPU    int
    AutoscalingTargetMemory int
    
    // Monitoring
    MetricsEnabled        bool
    ServiceMonitorEnabled bool
    NetworkPolicyEnabled  bool
}

func RenderWordPressValues(config WordPressConfig, outputPath string) error {
    tmpl, err := template.ParseFiles("values.yaml.tpl")
    if err != nil {
        return err
    }
    
    f, err := os.Create(outputPath)
    if err != nil {
        return err
    }
    defer f.Close()
    
    return tmpl.Execute(f, config)
}

// Example usage
func main() {
    // Control plane calculates all resource values based on business logic
    // (tier, usage patterns, customer preferences, etc.)
    config := WordPressConfig{
        TenantID:    "2afccad5-69b3-405a-9e0a-9dffa156aa2c",
        Environment: "production",
        
        WordPressVersion:        "latest",
        WordPressAdminUsername:  "admin",
        WordPressAdminPassword:  "SecurePass123!",
        WordPressAdminEmail:     "admin@example.com",
        WordPressAdminFirstName: "John",
        WordPressAdminLastName:  "Doe",
        WordPressBlogName:       "My Pro Blog",
        WordPressScheme:         "https",
        
        ReplicaCount:  2,
        CPURequest:    "500m",
        CPULimit:      "2000m",
        MemoryRequest: "1Gi",
        MemoryLimit:   "4Gi",
        StorageSize:   "50Gi",
        StorageClass:  "fast-ssd",
        
        EnableCache:          true,
        MultisiteEnabled:     true,
        MultisiteHost:        "example.com",
        MultisiteNetworkType: "subdomain",
        
        ServiceType:       "ClusterIP",
        IngressEnabled:    true,
        IngressClassName:  "nginx",
        PrimaryDomain:     "tenant-abc123.wp-saas.tw",
        IngressTLSEnabled: true,
        CertManagerIssuer: "letsencrypt-prod",
        
        DBHost:     "mysql.default.svc.cluster.local",
        DBPort:     3306,
        DBUsername: "wp_abc123",
        DBPassword: "DBPass123!",
        DBName:     "wp_abc123",
        
        SMTPHost:      "smtp.gmail.com",
        SMTPPort:      "587",
        SMTPUser:      "noreply@wp-saas.tw",
        SMTPPassword:  "SmtpPass123!",
        SMTPProtocol:  "tls",
        SMTPFromEmail: "noreply@wp-saas.tw",
        SMTPFromName:  "WordPress SaaS",
        
        MemcachedEnabled: true,
        CacheHost:        "memcached.default.svc.cluster.local",
        CachePort:        11211,
        
        PDBEnabled:              true,
        AutoscalingEnabled:      true,
        AutoscalingMinReplicas:  2,
        AutoscalingMaxReplicas:  5,
        AutoscalingTargetCPU:    70,
        AutoscalingTargetMemory: 70,
        
        MetricsEnabled:        true,
        ServiceMonitorEnabled: true,
        NetworkPolicyEnabled:  true,
    }
    
    err := RenderWordPressValues(config, "values-tenant-abc123.yaml")
    if err != nil {
        panic(err)
    }
}
```

## Integration with Terraform

The control plane should:

1. Calculate all resource values based on tier
2. Render the `values.yaml.tpl` template
3. Pass the rendered values to Terraform's Helm provider

Example Terraform integration:

```hcl
# modules/wordpress-deployment/main.tf

locals {
  # Render template with tenant-specific values
  # All values are pre-calculated by control plane
  values_content = templatefile("${path.module}/values.yaml.tpl", {
    # Tenant Identification
    tenant_id   = var.tenant_id
    environment = var.environment
    
    # WordPress Configuration
    wordpress_version            = var.wordpress_version
    wordpress_admin_username     = var.wordpress_admin_username
    wordpress_admin_password     = var.wordpress_admin_password
    wordpress_admin_email        = var.wordpress_admin_email
    wordpress_admin_first_name   = var.wordpress_admin_first_name
    wordpress_admin_last_name    = var.wordpress_admin_last_name
    wordpress_blog_name          = var.wordpress_blog_name
    wordpress_scheme             = var.wordpress_scheme
    
    # Resource Limits (pre-calculated by control plane)
    replica_count  = var.replica_count
    cpu_request    = var.cpu_request
    cpu_limit      = var.cpu_limit
    memory_request = var.memory_request
    memory_limit   = var.memory_limit
    storage_size   = var.storage_size
    storage_class  = var.storage_class
    
    # Features
    enable_cache          = var.enable_cache
    multisite_enabled     = var.multisite_enabled
    multisite_host        = var.multisite_host
    multisite_network_type = var.multisite_network_type
    
    # Networking
    service_type        = var.service_type
    ingress_enabled     = var.ingress_enabled
    ingress_class_name  = var.ingress_class_name
    primary_domain      = var.primary_domain
    ingress_tls_enabled = var.ingress_tls_enabled
    cert_manager_issuer = var.cert_manager_issuer
    
    # Database
    db_host     = var.db_host
    db_port     = var.db_port
    db_username = var.db_username
    db_password = var.db_password
    db_name     = var.db_name
    
    # SMTP
    smtp_host       = var.smtp_host
    smtp_port       = var.smtp_port
    smtp_user       = var.smtp_user
    smtp_password   = var.smtp_password
    smtp_protocol   = var.smtp_protocol
    smtp_from_email = var.smtp_from_email
    smtp_from_name  = var.smtp_from_name
    
    # Caching
    memcached_enabled = var.memcached_enabled
    cache_host        = var.cache_host
    cache_port        = var.cache_port
    
    # HA & Scaling
    pdb_enabled               = var.pdb_enabled
    autoscaling_enabled       = var.autoscaling_enabled
    autoscaling_min_replicas  = var.autoscaling_min_replicas
    autoscaling_max_replicas  = var.autoscaling_max_replicas
    autoscaling_target_cpu    = var.autoscaling_target_cpu
    autoscaling_target_memory = var.autoscaling_target_memory
    
    # Monitoring
    metrics_enabled         = var.metrics_enabled
    service_monitor_enabled = var.service_monitor_enabled
    network_policy_enabled  = var.network_policy_enabled
  })
}

resource "helm_release" "wordpress" {
  name       = "wordpress-${var.tenant_id}"
  repository = "https://charts.bitnami.com/bitnami"
  chart      = "wordpress"
  version    = "18.0.0"
  namespace  = var.namespace
  
  values = [local.values_content]
  
  timeout = 600
  wait    = true
}
```

## Best Practices

1. **Never hardcode sensitive values** in the template - pass them as variables
2. **Calculate ALL resource values** in the control plane based on business logic - Terraform only provisions infrastructure
3. **No business logic in Terraform** - no tier checks, no if/else based on customer type
4. **Use consistent naming** for tenant resources (e.g., `wordpress-${tenant_id}`)
5. **Validate inputs** before rendering the template
6. **Store rendered values** in a secure location for audit purposes
7. **Version control** the template file, not the rendered values

## Security Considerations

- **Passwords**: Generate strong random passwords for WordPress admin and database
- **SMTP Credentials**: Store in secrets management system (Vault, AWS Secrets Manager)
- **Database Credentials**: Rotate regularly and store securely
- **TLS Certificates**: Use cert-manager with Let's Encrypt for automatic SSL
- **Network Policies**: Enable for all tiers to isolate tenant traffic

---

**Last Updated:** November 2025  
**Version:** 1.0.0

