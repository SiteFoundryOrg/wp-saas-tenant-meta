resource "aws_db_instance" "tenant_database" {
  identifier     = local.db_identifier
  db_name        = local.database_name
  engine         = "mysql"
  engine_version = var.engine_version
  
  # Instance configuration
  instance_class        = var.db_instance_class
  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  storage_type          = "gp3"
  storage_encrypted     = var.storage_encrypted
  kms_key_id            = var.kms_key_id
  
  # Master credentials
  username = var.master_username
  password = var.master_password
  
  # Network configuration
  publicly_accessible    = var.publicly_accessible
  vpc_security_group_ids = [aws_security_group.tenant_db.id]
  db_subnet_group_name   = aws_db_subnet_group.tenant_db.name
  
  # High availability
  multi_az = var.multi_az
  
  # Backup configuration
  backup_retention_period = var.backup_retention_period
  backup_window           = var.backup_window
  maintenance_window      = var.maintenance_window
  
  # Snapshot configuration
  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = var.skip_final_snapshot ? null : local.final_snapshot_id
  copy_tags_to_snapshot     = true
  
  # Protection
  deletion_protection = var.deletion_protection
  
  # Performance Insights
  enabled_cloudwatch_logs_exports = ["error", "general", "slowquery"]
  
  # Tags
  tags = local.all_tags
  
  lifecycle {
    prevent_destroy = false
    ignore_changes = [
      final_snapshot_identifier,
    ]
  }
}

# Create a parameter group for custom MySQL settings
resource "aws_db_parameter_group" "tenant_params" {
  name   = "${local.db_identifier}-params"
  family = "mysql${split(".", var.engine_version)[0]}.${split(".", var.engine_version)[1]}"
  
  parameter {
    name  = "character_set_server"
    value = "utf8mb4"
  }
  
  parameter {
    name  = "collation_server"
    value = "utf8mb4_unicode_ci"
  }
  
  parameter {
    name  = "max_connections"
    value = "100"
  }
  
  tags = local.all_tags
}

