
locals {
  tenant_efs_name = "wp-tenant-${var.tenant_config.tenant_id}"
}

module "tenant-efs" {
  providers = {
    aws = aws.tw
  }
  source = "../../modules/storage/eks/efs"
  vpc_name = var.network_config.vpc_name
  tenant_efs_name = local.tenant_efs_name
  tenant_id = var.tenant_config.tenant_id
  # EFS 本身不依賴 K8s，可以在 Foundation layer 獨立建立
}

output "efs_id" {
  description = "The ID of the EFS file system"
  value       = module.tenant-efs.efs_id
}

