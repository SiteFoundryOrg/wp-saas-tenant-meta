# EFS PV/PVC for Tenant
# This creates a PersistentVolume and PersistentVolumeClaim using the EFS Access Point

# Data: Get EFS file system information
data "aws_efs_file_system" "main" {
  provider       = aws.tw
  creation_token = var.storage_config.efs_file_system_name
}

# Create PV/PVC for the tenant using the EFS Access Point
module "tenant-efs-pv" {
  providers = {
    kubernetes = kubernetes
  }
  
  source = "../modules/storage/efs-pv"
  
  # Tenant identification
  tenant_id   = var.tenant_config.tenant_id
  namespace   = module.k8s_env.namespace_name
  
  # EFS configuration - use the access point created in efs.tf
  efs_file_system_id  = data.aws_efs_file_system.main.id
  efs_access_point_id = module.tenant-efs.efs_access_point_id
  
  # Storage configuration
  reclaim_policy      = var.storage_config.efs_reclaim_policy
  
  # PVC naming
  pvc_name            = "wordpress-efs-pvc-${var.tenant_config.tenant_id}"
  
  depends_on = [
    module.k8s_env,
    module.tenant-efs
  ]
}

# Output for use in WordPress deployment
output "efs_pvc_name" {
  description = "Name of the EFS PersistentVolumeClaim"
  value       = module.tenant-efs-pv.pvc_name
}

output "efs_pv_name" {
  description = "Name of the EFS PersistentVolume"
  value       = module.tenant-efs-pv.pv_name
}

