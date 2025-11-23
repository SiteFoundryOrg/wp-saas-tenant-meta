# Database Connection
output "database" {
  description = "Complete database connection information (works for both shared and dedicated)"
  value = {
    type     = var.storage_config.is_shared ? "shared" : "dedicated"
    name     = local.db_name
    host     = local.db_host
    port     = local.db_port
    username = local.db_username
    password = local.db_password
  }
  sensitive = true
}

# S3 Storage Access
output "s3_storage" {
  description = "S3 bucket access credentials"
  value = {
    bucket_name       = local.s3_bucket_name
    access_key_id     = module.bucket-access.wp_s3_access_key_id
    secret_access_key = module.bucket-access.wp_s3_secret_access_key
  }
  sensitive = true
}

# EFS ID
output "efs_id" {
  description = "The ID of the EFS file system"
  value       = module.tenant-efs.efs_id
}


output "vpc_id" {
  description = "The ID of the VPC"
  value       = data.aws_vpc.vpc.id
}

output "vpc_cidr" {
  description = "The CIDR block of the VPC"
  value       = data.aws_vpc.vpc.cidr_block
}

output "subnets" {
  description = "The IDs of the subnets"
  value       = data.aws_subnets.all.ids
}