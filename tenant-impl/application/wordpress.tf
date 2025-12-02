locals {
  run_as_user  = 1001
  run_as_group = 1001
}

module "wordpress_small" {
  providers = {
    kubernetes = kubernetes
    helm       = helm
  }
  source = "../../modules/wordpress"

  enable_ha = true

  run_as_user  = local.run_as_user
  run_as_group = local.run_as_group

  # Tenant Identification
  tenant_id   = var.tenant_config.tenant_id
  namespace   = data.terraform_remote_state.k8s.outputs.kubernetes.namespace
  environment = var.tenant_config.environment


  # WordPress Configuration
  wordpress_version        = "latest"
  wordpress_admin_username = "admin"
  wordpress_admin_password = "ChangeMe123!" # Use random_password in production
  wordpress_admin_email    = "admin@small-site.com"
  wordpress_blog_name      = "Small WordPress Site"

  # Resource Limits (calculated by control plane)
  # Note: Must be within K8s LimitRange constraints
  cpu_request       = "100m"
  cpu_limit         = "500m" # Within container_max_cpu (1000m)
  memory_request    = "256Mi"
  memory_limit      = "1Gi" # Within container_max_memory (2Gi)
  storage_size      = "1Gi"
  storage_class     = data.terraform_remote_state.k8s.outputs.efs_storage_class_name
  existing_pvc_name = data.terraform_remote_state.k8s.outputs.efs_pvc_name

  # Features (calculated by control plane)
  enable_cache           = false
  multisite_enabled      = false
  multisite_host         = ""
  multisite_network_type = "subdomain"
  memcached_enabled      = false

  db_host     = data.terraform_remote_state.foundation.outputs.database.host
  db_port     = data.terraform_remote_state.foundation.outputs.database.port
  db_username = data.terraform_remote_state.foundation.outputs.database.username
  db_password = data.terraform_remote_state.foundation.outputs.database.password
  db_name     = data.terraform_remote_state.foundation.outputs.database.name

  # SMTP Configuration (optional)
  smtp_host       = ""
  smtp_port       = "587"
  smtp_user       = ""
  smtp_password   = ""
  smtp_protocol   = "tls"
  smtp_from_email = ""
  smtp_from_name  = ""

  # Caching
  cache_host = "localhost"
  cache_port = 11211

  # HA & Scaling (disabled for small config)
  pdb_enabled               = false
  autoscaling_enabled       = false
  autoscaling_min_replicas  = 2
  autoscaling_max_replicas  = 3
  autoscaling_target_cpu    = 80
  autoscaling_target_memory = 80

  # Monitoring (minimal for small config)
  metrics_enabled         = false
  service_monitor_enabled = false
  network_policy_enabled  = true

  #s3
  s3_access_key_id     = data.terraform_remote_state.foundation.outputs.s3_storage.access_key_id
  s3_secret_access_key = data.terraform_remote_state.foundation.outputs.s3_storage.secret_access_key
  s3_bucket            = data.terraform_remote_state.foundation.outputs.s3_storage.bucket_name
  s3_default_region    = "ap-east-2" # Taiwan

  github_personal_access_token = var.github_config.personal_access_token
}

