


variable "tenant_id" {
  description = "The ID of the tenant"
  type        = string
}

variable "user_password" {
  description = "The password of the user"
  type        = string
  sensitive   = true
}

variable "database_name" {
  description = "The name of the database"
  type        = string
}

variable "user_name" {
  description = "The name of the user"
  type        = string
}

variable "mysql_endpoint" {
  description = "The endpoint of the database (host:port)"
  type        = string
}