# WordPress Helm Deployment Module
# This module deploys WordPress using Helm with tenant-specific configuration
locals {
  buildin_plugin_names = "amazon-s3-and-cloudfront, w3-total-cache"
  # Render the values.yaml template with all tenant-specific variables
  wordpress_values = templatefile("${path.module}/values.yaml.tpl", {
    # Tenant Identification
    tenant_id   = var.tenant_id
    environment = var.environment

    run_as_user = var.run_as_user
    run_as_group = var.run_as_group
    
    # WordPress Configuration
    wordpress_version           = var.wordpress_version
    wordpress_admin_username    = var.wordpress_admin_username
    wordpress_admin_password    = var.wordpress_admin_password
    wordpress_admin_email       = var.wordpress_admin_email
    wordpress_admin_first_name  = var.wordpress_admin_first_name
    wordpress_admin_last_name   = var.wordpress_admin_last_name
    wordpress_blog_name         = var.wordpress_blog_name
    wordpress_scheme            = var.wordpress_scheme
    
    # Resource Limits (pre-calculated by control plane)
    replica_count  = var.replica_count
    cpu_request    = var.cpu_request
    cpu_limit      = var.cpu_limit
    memory_request = var.memory_request
    memory_limit   = var.memory_limit
    storage_size   = var.storage_size
    storage_class  = var.storage_class
    existing_pvc_name = var.existing_pvc_name
    
    # Features
    enable_cache           = var.enable_cache
    multisite_enabled      = var.multisite_enabled
    multisite_host         = var.multisite_host
    multisite_network_type = var.multisite_network_type
    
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

    # Plugin Installation
    plugin_names = local.buildin_plugin_names
  })
}

# Deploy WordPress using Helm
resource "helm_release" "wordpress" {
  name       = "wordpress-${var.tenant_id}"
  repository = var.helm_repository
  chart      = var.helm_chart
  version    = var.helm_chart_version
  namespace  = var.namespace
  
  values = [local.wordpress_values]
  
  # Helm release configuration
  timeout         = var.helm_timeout
  wait            = var.helm_wait
  wait_for_jobs   = var.helm_wait_for_jobs
  cleanup_on_fail = true
  force_update    = false
  
  # Atomic ensures rollback on failure
  atomic = var.helm_atomic
  
  # Additional Helm settings
  max_history = 10
  
  # Lifecycle management
  create_namespace = false  # Namespace should be created by k8s environment module
  
  depends_on = [
    # Ensure namespace exists before deploying
  ]

  lifecycle {
    # Note: replace_triggered_by cannot use variables, only resource references
    # To trigger replacement when PVC changes, we need to pass the PVC resource reference
    # For now, we rely on Helm values changes (e.g., existing_pvc_name) to trigger updates
    # The PVC name change in values will cause Helm to update the deployment
  }
}

# resource "kubernetes_manifest" "install-plugins-job" {
#   manifest = yamldecode(templatefile("${path.module}/plugin-installation.yaml.tpl", {
#     namespace         = var.namespace
#     existing_pvc_name = var.existing_pvc_name
#     buildin_plugin_names = local.buildin_plugin_names
#     wordpress_version   = var.wordpress_version
#     database_host       = var.db_host
#     database_port       = var.db_port
#     database_name       = var.db_name
#     database_user       = var.db_username
#     database_password   = var.db_password
#   }))
#   depends_on = [helm_release.wordpress]
# }