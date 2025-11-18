

variable "database_name" {
  description = "The name of the database"
  type        = string
  
}

variable "user_password" {
  description = "The password of the user"
  type        = string
  sensitive   = true
}


locals {
  user_name     = "wp_${substr(sha256(var.database_name), 0, 28)}"
}