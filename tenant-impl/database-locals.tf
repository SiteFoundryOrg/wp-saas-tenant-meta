locals {
  # ==========================================
  # Safe Config Accessors (避免 NPE)
  # ==========================================
  # 這些必須在最前面，因為 modules.tf 會使用它們
  shared_config    = var.storage_config.shared_db_config != null ? var.storage_config.shared_db_config : { master_password = "" }
  dedicated_config = var.storage_config.dedicated_db_config != null ? var.storage_config.dedicated_db_config : {
    vpc_name                = ""
    instance_class          = ""
    allocated_storage       = 0
    max_allocated_storage   = 0
    engine_version          = ""
    master_username         = ""
    master_password         = ""
    backup_retention_period = 0
    multi_az                = false
    skip_final_snapshot     = true
    deletion_protection     = false
    publicly_accessible     = false
    storage_encrypted       = false
    kms_key_id              = ""
    tags                    = {}
  }
  
  # ==========================================
  # Database Type Flags
  # ==========================================
  is_shared    = var.storage_config.db_type == "shared"
  is_dedicated = var.storage_config.db_type == "dedicated"
  
  # ==========================================
  # Module Outputs (Wrapped to Avoid Index Access)
  # ==========================================
  # Shared DB
  shared_db_name       = local.is_shared ? module.mysql-shared-db[0].database_name : null
  shared_db_user       = local.is_shared ? module.mysql-shared-user[0].database_user : null
  shared_db_password   = local.is_shared ? module.mysql-shared-user[0].database_password : null
  
  # Dedicated DB
  dedicated_db_name            = local.is_dedicated ? module.mysql-dedicated-db[0].database_name : null
  dedicated_db_endpoint        = local.is_dedicated ? module.mysql-dedicated-db[0].database_endpoint : null
  dedicated_db_address         = local.is_dedicated ? module.mysql-dedicated-db[0].database_address : null
  dedicated_db_port            = local.is_dedicated ? module.mysql-dedicated-db[0].database_port : null
  dedicated_db_arn             = local.is_dedicated ? module.mysql-dedicated-db[0].database_arn : null
  dedicated_db_resource_id     = local.is_dedicated ? module.mysql-dedicated-db[0].database_resource_id : null
  dedicated_db_master_username = local.is_dedicated ? module.mysql-dedicated-db[0].master_username : null
  dedicated_db_master_password = local.is_dedicated ? module.mysql-dedicated-db[0].master_password : null
  
  # ==========================================
  # Unified Database Connection (Guaranteed Non-Null)
  # ==========================================
  # 這些值保證不會是 null，後端可以直接使用而不需要檢查 optional
  db_name = local.is_shared ? local.shared_db_name : local.dedicated_db_name
  
  db_host = local.is_shared ? (
    split(":", var.provider_config.mysql_endpoint)[0]
  ) : (
    local.dedicated_db_address
  )
  
  db_port = local.is_shared ? (
    tonumber(split(":", var.provider_config.mysql_endpoint)[1])
  ) : (
    local.dedicated_db_port
  )
  
  db_username = local.is_shared ? local.shared_db_user : local.dedicated_db_master_username
  
  db_password = local.is_shared ? local.shared_db_password : local.dedicated_db_master_password
  
  db_endpoint = local.is_shared ? (
    var.provider_config.mysql_endpoint
  ) : (
    local.dedicated_db_endpoint
  )
}