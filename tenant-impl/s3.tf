locals {
  s3_bucket_name = "wp-saas-stg-tenant-media-store-${substr(var.tenant_config.tenant_id, 0, 6)}"
}

resource "aws_s3_bucket" "s3_bucket" {
  provider = aws.us
  bucket = local.s3_bucket_name
  tags = {
    TenantId = var.tenant_config.tenant_id
    ManagedBy = "Terraform"
  }
}

# S3 Bucket Access
module "bucket-access" {
  providers = {
    aws = aws.us
  }
  source      = "../modules/iam/bucket-access"
  bucket_name = local.s3_bucket_name
  tenant_id   = var.tenant_config.tenant_id

  depends_on = [
    aws_s3_bucket.s3_bucket
  ]
}


# ------------------------------------------
# 2. S3 Storage Access
# ------------------------------------------
output "s3_storage" {
  description = "S3 bucket access credentials"
  value = {
    bucket_name       = local.s3_bucket_name
    access_key_id     = module.bucket-access.wp_s3_access_key_id
    secret_access_key = module.bucket-access.wp_s3_secret_access_key
  }
  sensitive = true
}