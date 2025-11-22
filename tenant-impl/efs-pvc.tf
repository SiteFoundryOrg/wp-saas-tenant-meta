
locals {
  pvc_name = "wordpress-efs-pvc-${var.tenant_config.tenant_id}"
}

module "tenant-efs-pvc" {
  providers = {
    kubernetes = kubernetes
  }
  
  source = "../modules/storage/eks/efs-pvc"
  
  # Tenant identification
  tenant_id   = var.tenant_config.tenant_id
  namespace   = module.k8s_env.namespace_name
  
  # Storage configuration
  reclaim_policy      = var.storage_config.efs_reclaim_policy
  
  depends_on = [
    module.k8s_env
  ]
}

# Output for use in WordPress deployment
output "efs_pvc_name" {
  description = "Name of the EFS PersistentVolumeClaim"
  value       = module.tenant-efs-pvc.pvc_name
}
