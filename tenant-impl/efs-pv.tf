# EFS PV/PVC for Tenant
# This creates a PersistentVolume and PersistentVolumeClaim using NFS to mount EFS directly
# (No EFS CSI driver required)
# 
# IMPORTANT: This module also creates an initialization Job that creates the tenant directory
# in EFS before the PV/PVC is used. The Job mounts EFS root (/) and creates the directory
# with proper permissions (1000:1000, 755).
#
# Execution order:
# 1. EFS Access Point is created (defines root directory path)
# 2. Init Job is created and runs (creates the actual directory in EFS)
# 3. PV/PVC are created (references the directory path)
# 4. WordPress Pod starts (mounts the PV/PVC)
#
# Note: Terraform's depends_on only ensures Job is created, not that it completes.
# To verify Job completion before WordPress starts, check manually:
#   kubectl wait --for=condition=complete job/efs-init-<tenant-id> -n <namespace> --timeout=60s
locals {
  pvc_name = "wordpress-efs-pvc-${var.tenant_config.tenant_id}"

  # EFS configuration - use NFS DNS name and mount to root (/)
  # When using EFS Access Points with direct NFS mounting, mount to "/" and the
  # access point will automatically enforce the root directory path
  efs_mount_path = module.tenant-efs.efs_root_directory_path
}

module "tenant-efs-pv" {
  providers = {
    kubernetes = kubernetes
  }
  
  source = "../modules/storage/efs-pv"
  
  # Tenant identification
  tenant_id   = var.tenant_config.tenant_id
  namespace   = module.k8s_env.namespace_name
  
  
  efs_dns_name       = module.tenant-efs.efs_dns_name
  efs_mount_path     = local.efs_mount_path
  efs_access_point_id = module.tenant-efs.efs_access_point_id
  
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
