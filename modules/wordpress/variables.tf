# WordPress Helm Deployment Module - Variables
# All variables are explicit values calculated by the control plane

# ==========================================
# Tenant Identification
# ==========================================

variable "tenant_id" {
  description = "Unique tenant identifier (UUID)"
  type        = string
  
  validation {
    condition     = can(regex("^[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}$", var.tenant_id))
    error_message = "tenant_id must be a valid UUID"
  }
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "production"
  
  validation {
    condition     = contains(["production", "staging", "development"], var.environment)
    error_message = "environment must be one of: production, staging, development"
  }
}

variable "namespace" {
  description = "Kubernetes namespace for WordPress deployment"
  type        = string
}

# ==========================================
# WordPress Configuration
# ==========================================

variable "wordpress_version" {
  description = "WordPress Docker image tag"
  type        = string
  default     = "latest"
}

variable "wordpress_admin_username" {
  description = "WordPress admin username"
  type        = string
  default     = "admin"
}

variable "wordpress_admin_password" {
  description = "WordPress admin password"
  type        = string
  sensitive   = true
}

variable "wordpress_admin_email" {
  description = "WordPress admin email address"
  type        = string
}

variable "wordpress_admin_first_name" {
  description = "WordPress admin first name"
  type        = string
  default     = "Admin"
}

variable "wordpress_admin_last_name" {
  description = "WordPress admin last name"
  type        = string
  default     = "User"
}

variable "wordpress_blog_name" {
  description = "WordPress blog/site name"
  type        = string
}

variable "wordpress_scheme" {
  description = "WordPress URL scheme (http or https)"
  type        = string
  default     = "https"
  
  validation {
    condition     = contains(["http", "https"], var.wordpress_scheme)
    error_message = "wordpress_scheme must be either 'http' or 'https'"
  }
}

# ==========================================
# Resource Limits (Calculated by Control Plane)
# ==========================================

variable "replica_count" {
  description = "Number of WordPress pod replicas"
  type        = number
  default     = 1
  
  validation {
    condition     = var.replica_count >= 1 && var.replica_count <= 10
    error_message = "replica_count must be between 1 and 10"
  }
}

variable "cpu_request" {
  description = "CPU request (e.g., 100m, 1000m)"
  type        = string
}

variable "cpu_limit" {
  description = "CPU limit (e.g., 500m, 2000m)"
  type        = string
}

variable "memory_request" {
  description = "Memory request (e.g., 256Mi, 1Gi)"
  type        = string
}

variable "memory_limit" {
  description = "Memory limit (e.g., 1Gi, 4Gi)"
  type        = string
}

variable "storage_size" {
  description = "Persistent volume size (e.g., 10Gi, 50Gi)"
  type        = string
}

variable "storage_class" {
  description = "Storage class for persistent volume"
  type        = string
}

variable "existing_pvc_name" {
  description = "Name of existing PVC to use (e.g., EFS PVC). If set, persistence will use this PVC instead of creating a new one."
  type        = string
}

variable "efs_access_point_id" {
  description = "EFS Access Point ID - included in Helm values to trigger update when access point changes"
  type        = string
  default     = ""
}

# ==========================================
# Feature Flags
# ==========================================

variable "enable_cache" {
  description = "Enable W3 Total Cache plugin"
  type        = bool
  default     = false
}

variable "multisite_enabled" {
  description = "Enable WordPress Multisite"
  type        = bool
  default     = false
}

variable "multisite_host" {
  description = "Primary domain for WordPress Multisite"
  type        = string
  default     = ""
}

variable "multisite_network_type" {
  description = "Multisite network type (subdomain or subdirectory)"
  type        = string
  default     = "subdomain"
  
  validation {
    condition     = contains(["subdomain", "subdirectory"], var.multisite_network_type)
    error_message = "multisite_network_type must be either 'subdomain' or 'subdirectory'"
  }
}

# ==========================================
# Networking
# ==========================================

variable "service_type" {
  description = "Kubernetes service type"
  type        = string
  default     = "ClusterIP"
  
  validation {
    condition     = contains(["ClusterIP", "NodePort", "LoadBalancer"], var.service_type)
    error_message = "service_type must be one of: ClusterIP, NodePort, LoadBalancer"
  }
}

variable "ingress_enabled" {
  description = "Enable Ingress resource"
  type        = bool
  default     = true
}

variable "ingress_class_name" {
  description = "Ingress class name"
  type        = string
  default     = "nginx"
}

variable "primary_domain" {
  description = "Primary domain/hostname for the WordPress site"
  type        = string
}

variable "ingress_tls_enabled" {
  description = "Enable TLS/SSL for Ingress"
  type        = bool
  default     = true
}

variable "cert_manager_issuer" {
  description = "cert-manager ClusterIssuer name for SSL certificates"
  type        = string
  default     = "letsencrypt-prod"
}

# ==========================================
# Database Configuration
# ==========================================

variable "db_host" {
  description = "Database host address"
  type        = string
}

variable "db_port" {
  description = "Database port"
  type        = number
  default     = 3306
}

variable "db_username" {
  description = "Database username"
  type        = string
}

variable "db_password" {
  description = "Database password"
  type        = string
  sensitive   = true
}

variable "db_name" {
  description = "Database name"
  type        = string
}

# ==========================================
# SMTP Configuration
# ==========================================

variable "smtp_host" {
  description = "SMTP server host"
  type        = string
  default     = ""
}

variable "smtp_port" {
  description = "SMTP server port"
  type        = string
  default     = "587"
}

variable "smtp_user" {
  description = "SMTP username"
  type        = string
  default     = ""
}

variable "smtp_password" {
  description = "SMTP password"
  type        = string
  sensitive   = true
  default     = ""
}

variable "smtp_protocol" {
  description = "SMTP protocol (tls or ssl)"
  type        = string
  default     = "tls"
  
  validation {
    condition     = contains(["tls", "ssl", ""], var.smtp_protocol)
    error_message = "smtp_protocol must be either 'tls', 'ssl', or empty string"
  }
}

variable "smtp_from_email" {
  description = "SMTP from email address"
  type        = string
  default     = ""
}

variable "smtp_from_name" {
  description = "SMTP from name"
  type        = string
  default     = ""
}

# ==========================================
# Caching (Memcached)
# ==========================================

variable "memcached_enabled" {
  description = "Enable Memcached for caching"
  type        = bool
  default     = false
}

variable "cache_host" {
  description = "Cache server host (Memcached/Redis)"
  type        = string
  default     = "localhost"
}

variable "cache_port" {
  description = "Cache server port"
  type        = number
  default     = 11211
}

# ==========================================
# High Availability & Scaling
# ==========================================

variable "pdb_enabled" {
  description = "Enable Pod Disruption Budget"
  type        = bool
  default     = false
}

variable "autoscaling_enabled" {
  description = "Enable Horizontal Pod Autoscaler"
  type        = bool
  default     = false
}

variable "autoscaling_min_replicas" {
  description = "Minimum number of replicas for HPA"
  type        = number
  default     = 1
}

variable "autoscaling_max_replicas" {
  description = "Maximum number of replicas for HPA"
  type        = number
  default     = 1
}

variable "autoscaling_target_cpu" {
  description = "Target CPU utilization percentage for HPA"
  type        = number
  default     = 80
  
  validation {
    condition     = var.autoscaling_target_cpu >= 1 && var.autoscaling_target_cpu <= 100
    error_message = "autoscaling_target_cpu must be between 1 and 100"
  }
}

variable "autoscaling_target_memory" {
  description = "Target memory utilization percentage for HPA"
  type        = number
  default     = 80
  
  validation {
    condition     = var.autoscaling_target_memory >= 1 && var.autoscaling_target_memory <= 100
    error_message = "autoscaling_target_memory must be between 1 and 100"
  }
}

# ==========================================
# Monitoring & Observability
# ==========================================

variable "metrics_enabled" {
  description = "Enable Prometheus metrics exporter"
  type        = bool
  default     = false
}

variable "service_monitor_enabled" {
  description = "Enable Prometheus ServiceMonitor"
  type        = bool
  default     = false
}

variable "network_policy_enabled" {
  description = "Enable Kubernetes NetworkPolicy"
  type        = bool
  default     = true
}

# ==========================================
# Helm Configuration
# ==========================================

variable "helm_repository" {
  description = "Helm chart repository URL"
  type        = string
  default     = "https://charts.bitnami.com/bitnami"
}

variable "helm_chart" {
  description = "Helm chart name"
  type        = string
  default     = "wordpress"
}

variable "helm_chart_version" {
  description = "Helm chart version"
  type        = string
  default     = "18.0.0"
}

variable "helm_timeout" {
  description = "Helm release timeout in seconds"
  type        = number
  default     = 600
}

variable "helm_wait" {
  description = "Wait for Helm release to be ready"
  type        = bool
  default     = true
}

variable "helm_wait_for_jobs" {
  description = "Wait for Helm jobs to complete"
  type        = bool
  default     = true
}

variable "helm_atomic" {
  description = "Enable atomic Helm release (rollback on failure)"
  type        = bool
  default     = true
}

