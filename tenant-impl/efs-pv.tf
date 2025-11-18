# EFS PV/PVC for Tenant
# This creates a PersistentVolume and PersistentVolumeClaim using NFS to mount EFS directly
# (No EFS CSI driver required)
# Create PV/PVC for the tenant using NFS to mount EFS
locals {
  pvc_name = "wordpress-efs-pvc-${var.tenant_config.tenant_id}"

  # EFS configuration - use NFS DNS name and mount to root (/)
  # When using EFS Access Points with direct NFS mounting, mount to "/" and the
  # access point will automatically enforce the root directory path
  efs_mount_path = "/"
}

module "tenant-efs-pv" {
  providers = {
    kubernetes = kubernetes
  }
  
  source = "../modules/storage/efs-pv"
  
  # Tenant identification
  tenant_id   = var.tenant_config.tenant_id
  namespace   = module.k8s_env.namespace_name
  
  
  efs_dns_name   = module.tenant-efs.efs_dns_name
  efs_mount_path = local.efs_mount_path
  
  # Storage configuration
  reclaim_policy      = var.storage_config.efs_reclaim_policy
  
  # PVC naming
  pvc_name            = local.pvc_name
  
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

