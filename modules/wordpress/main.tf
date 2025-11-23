# WordPress Helm Deployment Module
# This module deploys WordPress using Helm with tenant-specific configuration


locals {
  release_name         = "wordpress-${var.tenant_id}"
  buildin_plugin_names = "amazon-s3-and-cloudfront w3-total-cache"
  # Render the values.yaml template with all tenant-specific variables
  wordpress_values = templatefile("${path.module}/values.yaml.tpl", {
    run_as_user  = var.run_as_user
    run_as_group = var.run_as_group
    # Tenant Identification
    tenant_id   = var.tenant_id
    environment = var.environment

    # WordPress Configuration
    wordpress_version          = var.wordpress_version
    wordpress_admin_username   = var.wordpress_admin_username
    wordpress_admin_password   = var.wordpress_admin_password
    wordpress_admin_email      = var.wordpress_admin_email
    wordpress_admin_first_name = var.wordpress_admin_first_name
    wordpress_admin_last_name  = var.wordpress_admin_last_name
    wordpress_blog_name        = var.wordpress_blog_name
    wordpress_scheme           = var.wordpress_scheme

    # Resource Limits (pre-calculated by control plane)
    replica_count     = var.replica_count
    cpu_request       = var.cpu_request
    cpu_limit         = var.cpu_limit
    memory_request    = var.memory_request
    memory_limit      = var.memory_limit
    storage_size      = var.storage_size
    storage_class     = var.storage_class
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

  values_hash = base64encode(local.wordpress_values)
}

resource "null_resource" "wordpress" {
  triggers = {
    values_hash = local.values_hash
  }
}

# Deploy WordPress using Helm
resource "helm_release" "wordpress" {
  name       = "wordpress-${lower(substr(local.values_hash, 0, 8))}"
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
  force_update    = true

  # Atomic ensures rollback on failure
  atomic = var.helm_atomic

  # Additional Helm settings
  max_history = 10

  # Lifecycle management
  create_namespace = false # Namespace should be created by k8s environment module

  lifecycle {
    create_before_destroy = false
  }
}





module "install-wp-plugins" {
  source               = "../k8s/job"
  name                 = "install-wp-plugins-${substr(var.tenant_id, 0, 8)}"
  namespace            = var.namespace
  service_account_name = local.service_account_name
  schedule             = "0 0 * * *"
  container_name       = "install-wp-plugins"
  image                = "bitnami/kubectl:latest"
  shell_script_path    = "${path.module}/install-wp-plugins.sh"
  env = {
    NAMESPACE    = var.namespace
    PLUGIN_NAMES = local.buildin_plugin_names
  }

  depends_on = [
    kubernetes_service_account.wp_k8s_operator
  ]
}

module "inject-s3-credentials" {
  source               = "../k8s/job"
  name                 = "inject-s3-credentials-${substr(var.tenant_id, 0, 8)}"
  namespace            = var.namespace
  service_account_name = local.service_account_name
  schedule             = "0 0 * * *"
  container_name       = "inject-s3-credentials"
  image                = "bitnami/kubectl:latest"
  shell_script_path    = "${path.module}/inject-s3-credentials.sh"
  env = {
    NAMESPACE             = var.namespace
    AWS_ACCESS_KEY_ID     = var.s3_access_key_id
    AWS_SECRET_ACCESS_KEY = var.s3_secret_access_key
    AWS_BUCKET            = var.s3_bucket
    AWS_DEFAULT_REGION    = var.s3_default_region
  }
  depends_on = [
    kubernetes_service_account.wp_k8s_operator
  ]
}