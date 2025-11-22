locals {
  aws_region = "ap-east-2"
  is_shared    = var.storage_config.db_type == "shared"
  is_dedicated = var.storage_config.db_type == "dedicated"
  
  db_name = "wp_${replace(var.tenant_config.tenant_id, "-", "_")}"
  db_port = 3306
  db_username = "wp_${substr(sha256(var.tenant_config.tenant_id), 0, 28)}"
  db_password = var.storage_config.db_user_password
  db_host = local.is_shared ? (
    split(":", module.mysql-shared-db.database_endpoint)[0]
  ) : (
    module.mysql-dedicated-db[0].database_address
  )

    # ==========================================
  # Safe Config Accessors (避免 NPE)
  # ==========================================
  # 這些必須在最前面，因為 modules.tf 會使用它們
  dedicated_config = var.storage_config.dedicated_db_config != null ? var.storage_config.dedicated_db_config : {
    vpc_name                = ""
    instance_class          = ""
    allocated_storage       = 0
    max_allocated_storage   = 0
    engine_version          = ""
    backup_retention_period = 0
    multi_az                = false
    skip_final_snapshot     = true
    deletion_protection     = false
    publicly_accessible     = false
    storage_encrypted       = false
    kms_key_id              = ""
  }

}

locals {
  bitnami_user = "1001"
  bitnami_group = "1001"
}