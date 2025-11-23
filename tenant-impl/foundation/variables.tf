# Basic Tenant Configuration
variable "tenant_config" {
  type = object({
    tenant_id   = string
    environment = string
  })
  description = "Basic tenant configuration"
}

# Storage Configuration
variable "storage_config" {
  type = object({
    db_type             = string # "shared" or "dedicated"
    
    # EFS PV/PVC Configuration
    efs_reclaim_policy     = optional(string, "Retain")
    efs_encrypt_in_transit = optional(bool, true)
    efs_availability_zones = optional(list(string), [])
    
    db_user_password = string
    # Dedicated DB Configuration
    dedicated_db_config = optional(object({
      vpc_name                = string
      instance_class          = string
      allocated_storage       = number
      max_allocated_storage   = number
      engine_version          = string
      backup_retention_period = number
      multi_az                = bool
      skip_final_snapshot     = bool
      deletion_protection     = bool
      publicly_accessible     = bool
      storage_encrypted       = bool
      kms_key_id              = optional(string)
    }))
  })
  description = "Storage related configuration (S3, MySQL, EFS)"
  sensitive   = true
  
  validation {
    condition     = contains(["shared", "dedicated"], var.storage_config.db_type)
    error_message = "db_type must be either 'shared' or 'dedicated'"
  }
}

# Provider Configuration
variable "provider_config" {
  type = object({
    mysql_endpoint   = string
    mysql_username   = string
    mysql_password   = string
    kube_config_path = string
  })
  description = "Provider connection configuration"
  sensitive   = true
}

variable "network_config" {
  type = object({
    vpc_name = string
  })
  description = "Network configuration"
}

