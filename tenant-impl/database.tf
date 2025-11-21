
# Shared MySQL Database
module "mysql-shared-db" {
  count = 0
  providers = {
    mysql = mysql
  }
  source    = "../modules/storage/mysql/shared"
  tenant_id = var.tenant_config.tenant_id
  database_name = local.db_name
  user_name = local.db_username
  user_password = local.db_password
}

# Dedicated MySQL Database (RDS Instance)
module "mysql-dedicated-db" {
  count = local.is_dedicated ? 1 : 0
  
  providers = {
    aws = aws.tw
  }
  source = "../modules/storage/mysql/dedicated"
  
  tenant_id               = var.tenant_config.tenant_id
  database_name           = local.db_name
  master_username         = local.db_username
  master_password         = local.db_password


  db_instance_class       = local.dedicated_config.instance_class
  allocated_storage       = local.dedicated_config.allocated_storage
  max_allocated_storage   = local.dedicated_config.max_allocated_storage
  engine_version          = local.dedicated_config.engine_version
  
  backup_retention_period = local.dedicated_config.backup_retention_period
  multi_az                = local.dedicated_config.multi_az
  vpc_name                = local.dedicated_config.vpc_name
  skip_final_snapshot     = local.dedicated_config.skip_final_snapshot
  deletion_protection     = local.dedicated_config.deletion_protection
  publicly_accessible    = local.dedicated_config.publicly_accessible
  storage_encrypted      = local.dedicated_config.storage_encrypted
  kms_key_id             = local.dedicated_config.kms_key_id
}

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
    username = local.db_username
    password = local.db_password
  }
  sensitive = true
}

module "mysql-bastion-proxy" {
  source = "../modules/k8s/bastion-proxy"
  namespace = module.k8s_env.namespace_name
  mysql_host = local.db_host
  mysql_user = local.db_username
  mysql_password = local.db_password
}