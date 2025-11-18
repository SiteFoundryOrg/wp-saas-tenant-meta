
# Shared MySQL Database
module "mysql-shared-db" {
  count = local.is_shared ? 1 : 0
  
  providers = {
    mysql = mysql
  }
  source    = "../modules/storage/mysql/shared"
  tenant_id = var.tenant_config.tenant_id
}

# Shared MySQL User
module "mysql-shared-user" {
  count = local.is_shared ? 1 : 0
  
  providers = {
    mysql = mysql
  }
  source        = "../modules/iam/mysql-access"
  database_name = local.db_name
  user_password = local.shared_config.master_password
}

# Dedicated MySQL Database (RDS Instance)
module "mysql-dedicated-db" {
  count = local.is_dedicated ? 1 : 0
  
  providers = {
    aws = aws.tw
  }
  source = "../modules/storage/mysql/dedicated"
  
  tenant_id               = var.tenant_config.tenant_id
  db_instance_class       = local.dedicated_config.instance_class
  allocated_storage       = local.dedicated_config.allocated_storage
  max_allocated_storage   = local.dedicated_config.max_allocated_storage
  engine_version          = local.dedicated_config.engine_version
  master_username         = local.dedicated_config.master_username
  master_password         = local.dedicated_config.master_password
  backup_retention_period = local.dedicated_config.backup_retention_period
  multi_az                = local.dedicated_config.multi_az
  vpc_name                = local.dedicated_config.vpc_name
  skip_final_snapshot     = local.dedicated_config.skip_final_snapshot
  deletion_protection     = local.dedicated_config.deletion_protection
  publicly_accessible    = local.dedicated_config.publicly_accessible
  storage_encrypted      = local.dedicated_config.storage_encrypted
  kms_key_id             = local.dedicated_config.kms_key_id
  tags                   = local.dedicated_config.tags
}

# ==========================================
# Tenant Configuration Outputs
# ==========================================
# 結構化的 outputs，便於後續串接與維護

# ------------------------------------------
# 1. Database Connection (統一介面)
# ------------------------------------------
output "database" {
  description = "Complete database connection information (works for both shared and dedicated)"
  value = {
    type     = var.storage_config.db_type
    name     = local.db_name
    host     = local.db_host
    port     = local.db_port
    endpoint = local.db_endpoint
    username = local.db_username
    password = local.db_password
  }
  sensitive = true
}