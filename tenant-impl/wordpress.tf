module "wordpress_small" {

  providers = {
    kubernetes = kubernetes
    helm = helm
  }
  source = "../modules/wordpress"

  run_as_user = local.bitnami_user
  run_as_group = local.bitnami_group
  
  # Tenant Identification
  tenant_id   = module.k8s_env.tenant_id
  namespace   = module.k8s_env.namespace_name
  environment = var.tenant_config.environment
  
  
  # WordPress Configuration
  wordpress_version        = "latest"
  wordpress_admin_username = "admin"
  wordpress_admin_password = "ChangeMe123!"  # Use random_password in production
  wordpress_admin_email    = "admin@small-site.com"
  wordpress_blog_name      = "Small WordPress Site"
  
  # Resource Limits (calculated by control plane)
  # Note: Must be within K8s LimitRange constraints
  replica_count  = 1
  cpu_request    = "100m"
  cpu_limit      = "500m"   # Within container_max_cpu (1000m)
  memory_request = "256Mi"
  memory_limit   = "1Gi"    # Within container_max_memory (2Gi)
  storage_size   = module.tenant-efs-pvc.storage_size
  storage_class  = module.tenant-efs-pvc.storage_class_name
  existing_pvc_name = module.tenant-efs-pvc.pvc_name
  
  # Features (calculated by control plane)
  enable_cache           = false
  multisite_enabled      = false
  multisite_host         = ""
  multisite_network_type = "subdomain"
  memcached_enabled      = false
  
  db_host     = local.db_host
  db_port     = local.db_port
  db_username = local.db_username
  db_password = local.db_password
  db_name     = local.db_name
  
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
  s3_access_key_id = module.bucket-access.wp_s3_access_key_id
  s3_secret_access_key = module.bucket-access.wp_s3_secret_access_key
  s3_bucket = local.s3_bucket_name
  s3_default_region = "us-east-1"
  depends_on = [ 
    module.tenant-efs-pvc,
    module.k8s_env,
  ]
}

output "wordpress" {
  description = "WordPress URLs for each host"
  value = {
    for host in local.ingress_hosts : host => {
      url       = "https://${host}"
      admin_url = "https://${host}/wp-admin"
      login_url = "https://${host}/wp-login.php"
    }
  }
}

