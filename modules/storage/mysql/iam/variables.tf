

variable "database_name" {
  description = "The name of the database"
  type        = string
  
}

variable "user_password" {
  description = "The password of the user"
  type        = string
  sensitive   = true
}

variable "user" {
  description = "The name of the user"
  type        = string
}