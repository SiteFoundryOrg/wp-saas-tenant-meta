# Kubernetes Environment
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

# EFS on K8s
output "efs_pvc_name" {
  description = "Name of the EFS PersistentVolumeClaim"
  value       = module.tenant-efs-on-k8s.pvc_name
}

output "efs_storage_class_name" {
  description = "Name of the EFS StorageClass"
  value       = module.tenant-efs-on-k8s.storage_class_name
}

