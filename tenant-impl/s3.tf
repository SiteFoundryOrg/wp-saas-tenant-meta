# S3 Bucket Access
module "bucket-access" {
  source      = "../modules/iam/bucket-access"
  bucket_name = var.storage_config.bucket_name
  tenant_id   = var.tenant_config.tenant_id
}


# ------------------------------------------
# 2. S3 Storage Access
# ------------------------------------------
output "s3_storage" {
  description = "S3 bucket access credentials"
  value = {
    bucket_name       = var.storage_config.bucket_name
    access_key_id     = module.bucket-access.wp_s3_access_key_id
    secret_access_key = module.bucket-access.wp_s3_secret_access_key
  }
  sensitive = true
}