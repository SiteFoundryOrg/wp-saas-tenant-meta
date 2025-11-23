
# Shared MySQL Database
module "mysql-shared-db" {
  count = 1
  providers = {
    mysql = mysql
  }
  source        = "../../modules/storage/mysql/shared"
  tenant_id     = var.tenant_config.tenant_id
  database_name = local.db_name
  user_name     = local.db_username
  user_password = local.db_password
  mysql_endpoint = var.provider_config.mysql_endpoint
}

# Dedicated MySQL Database (RDS Instance)
module "mysql-dedicated-db" {
  count  = local.is_shared ? 0 : 1
  source = "../../modules/storage/mysql/dedicated"

  tenant_id       = var.tenant_config.tenant_id
  database_name   = local.db_name
  master_username = local.db_username
  master_password = local.db_password


  db_instance_class     = local.dedicated_config.instance_class
  allocated_storage     = local.dedicated_config.allocated_storage
  max_allocated_storage = local.dedicated_config.max_allocated_storage
  engine_version        = local.dedicated_config.engine_version

  backup_retention_period = local.dedicated_config.backup_retention_period
  multi_az                = local.dedicated_config.multi_az
  vpc_name                = local.dedicated_config.vpc_name
  skip_final_snapshot     = local.dedicated_config.skip_final_snapshot
  deletion_protection     = local.dedicated_config.deletion_protection
  publicly_accessible     = local.dedicated_config.publicly_accessible
  storage_encrypted       = local.dedicated_config.storage_encrypted
  kms_key_id              = local.dedicated_config.kms_key_id
}
