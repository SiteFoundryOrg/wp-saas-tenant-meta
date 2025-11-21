variable "tenant_id" {
  description = "The ID of the tenant"
  type        = string
}

variable "db_instance_class" {
  description = "RDS instance class (e.g., db.t3.micro, db.t3.small)"
  type        = string
  default     = "db.t3.micro"
}

variable "allocated_storage" {
  description = "Allocated storage in GB"
  type        = number
  default     = 20
}

variable "max_allocated_storage" {
  description = "Maximum allocated storage for autoscaling in GB"
  type        = number
  default     = 100
}

variable "engine_version" {
  description = "MySQL engine version"
  type        = string
  default     = "8.0.43"
}

variable "master_username" {
  description = "Master username for the database"
  type        = string
}

variable "master_password" {
  description = "Master password for the database"
  type        = string
  sensitive   = true
}

variable "backup_retention_period" {
  description = "Backup retention period in days"
  type        = number
  default     = 7
}

variable "multi_az" {
  description = "Enable Multi-AZ deployment"
  type        = bool
  default     = false
}

variable "vpc_name" {
  description = "VPC name"
  type        = string
}

variable "skip_final_snapshot" {
  description = "Skip final snapshot when destroying"
  type        = bool
  default     = false
}

variable "deletion_protection" {
  description = "Enable deletion protection"
  type        = bool
  default     = true
}

variable "publicly_accessible" {
  description = "Make the instance publicly accessible"
  type        = bool
  default     = false
}

variable "storage_encrypted" {
  description = "Enable storage encryption"
  type        = bool
  default     = true
}

variable "kms_key_id" {
  description = "KMS key ID for storage encryption"
  type        = string
  default     = null
}

variable "tags" {
  description = "Additional tags for the RDS instance"
  type        = map(string)
  default     = {}
}

variable "maintenance_window" {
  description = "Maintenance window"
  type        = string
  default     = "mon:04:00-mon:05:00"
}

variable "backup_window" {
  description = "Backup window"
  type        = string
  default     = "03:00-04:00"
}

variable "database_name" {
  description = "The name of the database"
  type        = string
}

locals {
  db_identifier        = "wp-tenant-${var.tenant_id}"
  final_snapshot_id    = "wp-tenant-${var.tenant_id}-final-snapshot-${formatdate("YYYY-MM-DD-hhmm", timestamp())}"
  default_tags = {
    TenantId    = var.tenant_id
    ManagedBy   = "Terraform"
    DatabaseType = "dedicated"
  }
  
  all_tags = merge(local.default_tags, var.tags)
}

