
resource "aws_s3_bucket_public_access_block" "s3_bucket_pab" {
  bucket = var.bucket_id

  # 禁用所有 Block Public Access 设置
  # 这样插件可以使用 public-read ACL，但实际访问仍由 bucket policy 控制
  block_public_acls       = false  # 关键：允许设置 public ACLs
  block_public_policy     = true   # 阻止公共策略（安全）
  ignore_public_acls      = false  # 不忽略 public ACLs
  restrict_public_buckets  = true   # 限制公共 bucket 访问（安全）
}

# Enable ACLs on the bucket (required for WP Offload Media plugin)
resource "aws_s3_bucket_ownership_controls" "s3_bucket_ownership" {
  bucket = var.bucket_id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

# Allow ACLs on the bucket
resource "aws_s3_bucket_acl" "s3_bucket_acl" {
  depends_on = [aws_s3_bucket_ownership_controls.s3_bucket_ownership]

  bucket = var.bucket_id
  acl    = "private"
}