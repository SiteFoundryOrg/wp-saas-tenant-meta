variable "storage_class_name" {
  description = "Name of the storage class to create"
  type        = string
}

variable "efs_file_system_id" {
  description = "The ID of the EFS file system"
  type        = string
}

variable "uid" {
  description = "UID of the EFS file system"
  type        = string
}

variable "gid" {
  description = "GID of the EFS file system"
  type        = string
}