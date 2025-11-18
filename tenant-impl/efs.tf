module "tenant-efs" {
  providers = {
    aws = aws.tw
  }
  source = "../modules/storage/efs"
  efs_file_system_name = var.storage_config.efs_file_system_name
  tenant_id = var.tenant_config.tenant_id
  region = "ap-east-2" # Taiwan region
}

output "efs_access_point_id" {
  description = "The ID of the created EFS access point"
  value = module.tenant-efs.efs_access_point_id
}