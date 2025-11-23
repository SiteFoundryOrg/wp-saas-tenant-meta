

locals {
  pvc_name = "wordpress-efs-pvc-${var.tenant_config.tenant_id}"
  storage_class_name = "efs-sc-${var.tenant_config.tenant_id}"
  tenant_efs_name = "wp-tenant-${var.tenant_config.tenant_id}"
}

module "tenant-efs" {
  providers = {
    aws = aws.tw
  }
  source = "../modules/storage/eks/efs"
  vpc_id = data.aws_vpc.vpc.id
  subnets = data.aws_subnets.subnets.ids
  vpc_cidr = data.aws_vpc.vpc.cidr_block
  tenant_efs_name = local.tenant_efs_name
  tenant_id = var.tenant_config.tenant_id
  depends_on = [
    module.k8s_env
  ]
}

module "tenant-efs-on-k8s" {
  providers = {
    kubernetes = kubernetes
  }
  
  source = "../modules/storage/eks/efs-on-k8s"
  # Tenant identification
  tenant_id   = var.tenant_config.tenant_id
  namespace   = module.k8s_env.namespace_name
  
  # Storage configuration
  reclaim_policy      = var.storage_config.efs_reclaim_policy
  
  depends_on = [
    module.k8s_env
  ]
  gid = local.run_as_group
  uid = local.run_as_user
  efs_file_system_id = module.tenant-efs.efs_id
  storage_class_name = local.storage_class_name
  pvc_name = local.pvc_name
}

# Output for use in WordPress deployment
output "efs_pvc_name" {
  description = "Name of the EFS PersistentVolumeClaim"
  value       = module.tenant-efs-on-k8s.pvc_name
}


output "efs_id" {
  description = "The ID of the EFS file system"
  value       = module.tenant-efs.efs_id
}