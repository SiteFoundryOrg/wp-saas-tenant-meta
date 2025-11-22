# ------------------------------------------
# 4. Tenant Summary (Quick Reference)
# ------------------------------------------
output "tenant_summary" {
  description = "High-level tenant configuration summary"
  value = {
    tenant_id     = var.tenant_config.tenant_id
    database_type = var.storage_config.db_type
    k8s_namespace = module.k8s_env.namespace_name
    s3_bucket     = local.s3_bucket_name
  }
  sensitive = true
}