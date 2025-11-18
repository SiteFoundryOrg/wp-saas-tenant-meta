variable "efs_file_system_name" {
  description = "The name of the EFS file system"
  type        = string
}

variable "tenant_id" {
  description = "The ID of the tenant"
  type        = string
}

variable "region" {
  description = "AWS region where the EFS file system is located"
  type        = string
}