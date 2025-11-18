# # Example: WordPress Deployment for Different Configuration Sizes
# # This file demonstrates how to use the WordPress module with different resource configurations
# # Note: Resource values are calculated by control plane, not based on "tier" in Terraform

# # ==========================================
# # Example 1: Small Configuration
# # ==========================================
# # Suitable for: Personal blogs, small websites, development/testing

# module "wordpress_small" {
#   source = "../modules/wordpress"
  
#   # Tenant Identification
#   tenant_id   = "tenant-001-uuid"
#   environment = "production"
#   namespace   = "tenant-001"
  
#   # WordPress Configuration
#   wordpress_version        = "latest"
#   wordpress_admin_username = "admin"
#   wordpress_admin_password = "ChangeMe123!"  # Use random_password in production
#   wordpress_admin_email    = "admin@small-site.com"
#   wordpress_blog_name      = "Small WordPress Site"
#   wordpress_scheme         = "https"
  
#   # Resource Limits (calculated by control plane)
#   replica_count  = 1
#   cpu_request    = "100m"
#   cpu_limit      = "500m"
#   memory_request = "256Mi"
#   memory_limit   = "1Gi"
#   storage_size   = "10Gi"
#   storage_class  = "local-path"
  
#   # Features (calculated by control plane)
#   enable_cache      = false
#   multisite_enabled = false
#   memcached_enabled = false
  
#   # Networking
#   service_type        = "ClusterIP"
#   ingress_enabled     = true
#   ingress_class_name  = "nginx"
#   primary_domain      = "small-site.wp-saas.tw"
#   ingress_tls_enabled = true
#   cert_manager_issuer = "letsencrypt-prod"
  
#   # Database
#   db_host     = module
#   db_port     = 3306
#   db_username = "wp_small"
#   db_password = "db_password_123"  # Use secrets in production
#   db_name     = "wp_small"
  
#   # HA & Scaling (disabled for small config)
#   pdb_enabled         = false
#   autoscaling_enabled = false
  
#   # Monitoring (minimal for small config)
#   metrics_enabled         = false
#   service_monitor_enabled = false
#   network_policy_enabled  = true
# }

# # ==========================================
# # Example 2: Medium Configuration
# # ==========================================
# # Suitable for: Small businesses, growing websites, content creators

# module "wordpress_medium" {
#   source = "../modules/wordpress"
  
#   # Tenant Identification
#   tenant_id   = "tenant-002-uuid"
#   environment = "production"
#   namespace   = "tenant-002"
  
#   # WordPress Configuration
#   wordpress_version        = "6.4.2"
#   wordpress_admin_username = "admin"
#   wordpress_admin_password = "SecurePass456!"
#   wordpress_admin_email    = "admin@medium-site.com"
#   wordpress_blog_name      = "Medium WordPress Site"
#   wordpress_scheme         = "https"
  
#   # Resource Limits (calculated by control plane)
#   replica_count  = 1
#   cpu_request    = "250m"
#   cpu_limit      = "1000m"
#   memory_request = "512Mi"
#   memory_limit   = "2Gi"
#   storage_size   = "20Gi"
#   storage_class  = "standard"
  
#   # Features (calculated by control plane)
#   enable_cache           = true
#   multisite_enabled      = true
#   multisite_host         = "medium-site.com"
#   multisite_network_type = "subdomain"
#   memcached_enabled      = true
  
#   # Networking
#   service_type        = "ClusterIP"
#   ingress_enabled     = true
#   ingress_class_name  = "nginx"
#   primary_domain      = "medium-site.com"
#   ingress_tls_enabled = true
#   cert_manager_issuer = "letsencrypt-prod"
  
#   # Database
#   db_host     = "mysql.default.svc.cluster.local"
#   db_port     = 3306
#   db_username = "wp_medium"
#   db_password = "db_password_456"
#   db_name     = "wp_medium"
  
#   # SMTP Configuration
#   smtp_host       = "smtp.gmail.com"
#   smtp_port       = "587"
#   smtp_user       = "noreply@medium-site.com"
#   smtp_password   = "smtp_password_456"
#   smtp_protocol   = "tls"
#   smtp_from_email = "noreply@medium-site.com"
#   smtp_from_name  = "Medium Site"
  
#   # Caching
#   cache_host = "memcached.default.svc.cluster.local"
#   cache_port = 11211
  
#   # HA & Scaling (disabled for medium config)
#   pdb_enabled         = false
#   autoscaling_enabled = false
  
#   # Monitoring (enabled for medium config)
#   metrics_enabled         = true
#   service_monitor_enabled = false
#   network_policy_enabled  = true
# }

# # ==========================================
# # Example 3: Large Configuration with HA
# # ==========================================
# # Suitable for: Medium enterprises, high-traffic websites, professional e-commerce

# module "wordpress_large" {
#   source = "../modules/wordpress"
  
#   # Tenant Identification
#   tenant_id   = "tenant-003-uuid"
#   environment = "production"
#   namespace   = "tenant-003"
  
#   # WordPress Configuration
#   wordpress_version          = "6.4.2"
#   wordpress_admin_username   = "admin"
#   wordpress_admin_password   = "VerySecure789!"
#   wordpress_admin_email      = "admin@large-site.com"
#   wordpress_admin_first_name = "John"
#   wordpress_admin_last_name  = "Doe"
#   wordpress_blog_name        = "Large WordPress Site"
#   wordpress_scheme           = "https"
  
#   # Resource Limits (calculated by control plane)
#   replica_count  = 2
#   cpu_request    = "500m"
#   cpu_limit      = "2000m"
#   memory_request = "1Gi"
#   memory_limit   = "4Gi"
#   storage_size   = "50Gi"
#   storage_class  = "fast-ssd"
  
#   # Features (calculated by control plane)
#   enable_cache           = true
#   multisite_enabled      = true
#   multisite_host         = "large-site.com"
#   multisite_network_type = "subdomain"
#   memcached_enabled      = true
  
#   # Networking
#   service_type        = "ClusterIP"
#   ingress_enabled     = true
#   ingress_class_name  = "nginx"
#   primary_domain      = "large-site.com"
#   ingress_tls_enabled = true
#   cert_manager_issuer = "letsencrypt-prod"
  
#   # Database
#   db_host     = "mysql-primary.default.svc.cluster.local"
#   db_port     = 3306
#   db_username = "wp_large"
#   db_password = "db_password_789"
#   db_name     = "wp_large"
  
#   # SMTP Configuration
#   smtp_host       = "smtp.sendgrid.net"
#   smtp_port       = "587"
#   smtp_user       = "apikey"
#   smtp_password   = "sendgrid_api_key"
#   smtp_protocol   = "tls"
#   smtp_from_email = "noreply@large-site.com"
#   smtp_from_name  = "Large Site"
  
#   # Caching
#   cache_host = "memcached.default.svc.cluster.local"
#   cache_port = 11211
  
#   # HA & Scaling (enabled for large config)
#   pdb_enabled               = true
#   autoscaling_enabled       = true
#   autoscaling_min_replicas  = 2
#   autoscaling_max_replicas  = 5
#   autoscaling_target_cpu    = 70
#   autoscaling_target_memory = 70
  
#   # Monitoring (full monitoring for large config)
#   metrics_enabled         = true
#   service_monitor_enabled = true
#   network_policy_enabled  = true
# }

# # ==========================================
# # Example 4: High-Performance Configuration
# # ==========================================
# # Suitable for: Large e-commerce, enterprise applications, high-traffic sites

# module "wordpress_high_performance" {
#   source = "../modules/wordpress"
  
#   # Tenant Identification
#   tenant_id   = "tenant-004-uuid"
#   environment = "production"
#   namespace   = "tenant-004"
  
#   # WordPress Configuration
#   wordpress_version          = "6.4.2"
#   wordpress_admin_username   = "admin"
#   wordpress_admin_password   = "UltraSecure000!"
#   wordpress_admin_email      = "admin@ecommerce-site.com"
#   wordpress_admin_first_name = "Jane"
#   wordpress_admin_last_name  = "Smith"
#   wordpress_blog_name        = "High-Performance E-Commerce Site"
#   wordpress_scheme           = "https"
  
#   # Resource Limits (calculated by control plane)
#   replica_count  = 3
#   cpu_request    = "1000m"
#   cpu_limit      = "4000m"
#   memory_request = "2Gi"
#   memory_limit   = "8Gi"
#   storage_size   = "100Gi"
#   storage_class  = "fast-ssd"
  
#   # Features (calculated by control plane)
#   enable_cache           = true
#   multisite_enabled      = true
#   multisite_host         = "ecommerce-site.com"
#   multisite_network_type = "subdomain"
#   memcached_enabled      = true
  
#   # Networking
#   service_type        = "ClusterIP"
#   ingress_enabled     = true
#   ingress_class_name  = "nginx"
#   primary_domain      = "ecommerce-site.com"
#   ingress_tls_enabled = true
#   cert_manager_issuer = "letsencrypt-prod"
  
#   # Database (dedicated RDS instance)
#   db_host     = "ecommerce-db.abc123.us-east-1.rds.amazonaws.com"
#   db_port     = 3306
#   db_username = "wp_ecommerce"
#   db_password = "db_password_000"
#   db_name     = "wp_ecommerce"
  
#   # SMTP Configuration
#   smtp_host       = "smtp.sendgrid.net"
#   smtp_port       = "587"
#   smtp_user       = "apikey"
#   smtp_password   = "sendgrid_api_key_ecommerce"
#   smtp_protocol   = "tls"
#   smtp_from_email = "orders@ecommerce-site.com"
#   smtp_from_name  = "E-Commerce Site"
  
#   # Caching (dedicated Redis/Memcached)
#   cache_host = "redis-master.default.svc.cluster.local"
#   cache_port = 6379
  
#   # HA & Scaling (aggressive scaling for high performance)
#   pdb_enabled               = true
#   autoscaling_enabled       = true
#   autoscaling_min_replicas  = 3
#   autoscaling_max_replicas  = 10
#   autoscaling_target_cpu    = 60
#   autoscaling_target_memory = 60
  
#   # Monitoring (comprehensive monitoring)
#   metrics_enabled         = true
#   service_monitor_enabled = true
#   network_policy_enabled  = true
# }

# # ==========================================
# # Outputs
# # ==========================================

# output "small_site_url" {
#   description = "Small site URL"
#   value       = module.wordpress_small.wordpress_url
# }

# output "medium_site_url" {
#   description = "Medium site URL"
#   value       = module.wordpress_medium.wordpress_url
# }

# output "large_site_url" {
#   description = "Large site URL"
#   value       = module.wordpress_large.wordpress_url
# }

# output "high_performance_site_url" {
#   description = "High-performance site URL"
#   value       = module.wordpress_high_performance.wordpress_url
# }

# output "resource_summary" {
#   description = "Resource configuration summary for all sites"
#   value = {
#     small = module.wordpress_small.resource_configuration
#     medium = module.wordpress_medium.resource_configuration
#     large = module.wordpress_large.resource_configuration
#     high_performance = module.wordpress_high_performance.resource_configuration
#   }
# }

