locals {
  pvc_name           = "wordpress-efs-pvc-${var.tenant_config.tenant_id}"
  storage_class_name = "efs-sc-${var.tenant_config.tenant_id}"
  run_as_user        = 1001
  run_as_group       = 1001
}

module "tenant-efs-on-k8s" {
  providers = {
    kubernetes = kubernetes
  }

  source = "../../modules/storage/eks/efs-on-k8s"
  # Tenant identification
  tenant_id = var.tenant_config.tenant_id
  namespace = module.k8s_env.namespace_name

  # Storage configuration
  reclaim_policy = var.storage_config.efs_reclaim_policy

  depends_on = [
    module.k8s_env
  ]
  gid                = local.run_as_group
  uid                = local.run_as_user
  efs_file_system_id = data.terraform_remote_state.foundation.outputs.efs_id
  storage_class_name = local.storage_class_name
  pvc_name           = local.pvc_name
}

