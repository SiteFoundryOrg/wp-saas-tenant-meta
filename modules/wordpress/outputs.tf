# WordPress Helm Deployment Module - Outputs

output "release_name" {
  description = "Helm release name"
  value       = helm_release.wordpress.name
}

output "release_namespace" {
  description = "Kubernetes namespace where WordPress is deployed"
  value       = helm_release.wordpress.namespace
}

output "release_status" {
  description = "Helm release status"
  value       = helm_release.wordpress.status
}

output "release_version" {
  description = "Helm release version"
  value       = helm_release.wordpress.version
}

output "chart_version" {
  description = "Helm chart version used"
  value       = helm_release.wordpress.chart
}

output "wordpress_url" {
  description = "WordPress site URL"
  value       = "${var.wordpress_scheme}://${var.primary_domain}"
}

output "wordpress_admin_url" {
  description = "WordPress admin URL"
  value       = "${var.wordpress_scheme}://${var.primary_domain}/wp-admin"
}

output "tenant_id" {
  description = "Tenant ID"
  value       = var.tenant_id
}

output "resource_configuration" {
  description = "Resource configuration summary"
  value = {
    replicas       = var.replica_count
    cpu_request    = var.cpu_request
    cpu_limit      = var.cpu_limit
    memory_request = var.memory_request
    memory_limit   = var.memory_limit
    storage_size   = var.storage_size
    storage_class  = var.storage_class
  }
}

output "feature_flags" {
  description = "Enabled features"
  value = {
    cache_enabled      = var.enable_cache
    multisite_enabled  = var.multisite_enabled
    memcached_enabled  = var.memcached_enabled
    metrics_enabled    = var.metrics_enabled
    autoscaling_enabled = var.autoscaling_enabled
  }
}

output "database_connection" {
  description = "Database connection information (sensitive)"
  value = {
    host     = var.db_host
    port     = var.db_port
    name     = var.db_name
    username = var.db_username
  }
  sensitive = true
}

