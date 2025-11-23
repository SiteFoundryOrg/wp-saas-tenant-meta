
locals {
  tenant_efs_name = "wp-tenant-${var.tenant_config.tenant_id}"
}

module "tenant-efs" {
  source          = "../../modules/storage/eks/efs"
  vpc_id          = data.aws_vpc.vpc.id
  subnets         = data.aws_subnets.all.ids
  vpc_cidr        = data.aws_vpc.vpc.cidr_block
  tenant_efs_name = local.tenant_efs_name
  tenant_id       = var.tenant_config.tenant_id
}
