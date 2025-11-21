# Variables for Bastion Proxy Module
variable "namespace" {
  description = "Kubernetes namespace where the pod will be created"
  type        = string
}

variable "mysql_host" {
  description = "MySQL database host address"
  type        = string
}

variable "mysql_user" {
  description = "MySQL database username"
  type        = string
}

variable "mysql_password" {
  description = "MySQL database password (if provided, a secret will be created). If null, use existing secret via password_secret_name"
  type        = string
  sensitive   = true
  default     = null
}
