module "wordpress_small" {
  source = "../modules/wordpress"
  
  # Tenant Identification
  tenant_id   = module.k8s_env.tenant_id
  environment = module.k8s_env.environment
  namespace   = module.k8s_env.namespace_name
  
  # WordPress Configuration
  wordpress_version        = "latest"
  wordpress_admin_username = "admin"
  wordpress_admin_password = "ChangeMe123!"  # Use random_password in production
  wordpress_admin_email    = "admin@small-site.com"
  wordpress_blog_name      = "Small WordPress Site"
  wordpress_scheme         = "https"
  
  # Resource Limits (calculated by control plane)
  replica_count  = 1
  cpu_request    = module.k8s_env.resource_limits.cpu_request
  cpu_limit      = module.k8s_env.resource_limits.cpu_limit
  memory_request = module.k8s_env.resource_limits.memory_request
  memory_limit   = module.k8s_env.resource_limits.memory_limit
  storage_size   = module.k8s_env.resource_limits.storage
  storage_class  = module.k8s_env.resource_limits.storage_class
  
  # Features (calculated by control plane)
  enable_cache      = false
  multisite_enabled = false
  memcached_enabled = false
  
  # Networking
  service_type        = "ClusterIP"
  ingress_enabled     = true
  ingress_class_name  = "nginx"
  primary_domain      = "small-site.wp-saas.tw"
  ingress_tls_enabled = true
  cert_manager_issuer = "letsencrypt-prod"
  
  # Database
  db_host     = local.db_host
  db_port     = local.db_port
  db_username = local.db_username
  db_password = local.db_password
  db_name     = local.db_name
  
  # HA & Scaling (disabled for small config)
  pdb_enabled         = false
  autoscaling_enabled = false
  
  # Monitoring (minimal for small config)
  metrics_enabled         = false
  service_monitor_enabled = false
  network_policy_enabled  = true
}