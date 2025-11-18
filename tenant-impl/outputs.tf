# ==========================================
# Tenant Configuration Outputs
# ==========================================
# 結構化的 outputs，便於後續串接與維護

# ------------------------------------------
# 1. Database Connection (統一介面)
# ------------------------------------------
output "database" {
  description = "Complete database connection information (works for both shared and dedicated)"
  value = {
    type     = var.storage_config.db_type
    name     = local.db_name
    host     = local.db_host
    port     = local.db_port
    endpoint = local.db_endpoint
    username = local.db_username
    password = local.db_password
  }
  sensitive = true
}

# ------------------------------------------
# 2. S3 Storage Access
# ------------------------------------------
output "s3_storage" {
  description = "S3 bucket access credentials"
  value = {
    bucket_name       = var.storage_config.bucket_name
    access_key_id     = module.bucket-access.wp_s3_access_key_id
    secret_access_key = module.bucket-access.wp_s3_secret_access_key
  }
  sensitive = true
}

# ------------------------------------------
# 3. Kubernetes Environment
# ------------------------------------------
output "kubernetes" {
  description = "Kubernetes environment configuration"
  value = {
    namespace        = module.k8s_env.namespace_name
    service_account  = module.k8s_env.service_account_name
    resource_quota   = module.k8s_env.resource_quota_name
    limit_range      = module.k8s_env.limit_range_name
    priority_class   = module.k8s_env.priority_class_name
    network_policies = module.k8s_env.network_policies
    resource_limits  = module.k8s_env.resource_limits
  }
}

# ------------------------------------------
# 4. Tenant Summary (Quick Reference)
# ------------------------------------------
output "tenant_summary" {
  description = "High-level tenant configuration summary"
  value = {
    tenant_id     = var.tenant_config.tenant_id
    database_type = var.storage_config.db_type
    k8s_namespace = module.k8s_env.namespace_name
    s3_bucket     = var.storage_config.bucket_name
  }
  sensitive = true
}