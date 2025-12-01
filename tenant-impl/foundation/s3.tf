locals {
  # 移除 "stg"，改為通用命名
  s3_bucket_name = "wp-saas-tenant-media-store-${substr(var.tenant_config.tenant_id, 0, 6)}"
  number_of_days = 14
}

resource "aws_s3_bucket" "s3_bucket" {
  bucket = local.s3_bucket_name
  tags = {
    TenantId  = var.tenant_config.tenant_id
    ManagedBy = "Terraform"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "s3_bucket_lifecycle" {
  bucket = aws_s3_bucket.s3_bucket.id
  rule {
    id     = "delete-backups-older-than-${local.number_of_days}-days"
    status = "Enabled"

    filter {
      prefix = "backup/"
    }
    expiration {
      days = local.number_of_days
    }
  }
}

# S3 Bucket Access
module "bucket-access" {
  source      = "../../modules/iam/bucket-access"
  bucket_id = aws_s3_bucket.s3_bucket.id
  bucket_name = local.s3_bucket_name
  tenant_id   = var.tenant_config.tenant_id

  depends_on = [
    aws_s3_bucket.s3_bucket
  ]
}

