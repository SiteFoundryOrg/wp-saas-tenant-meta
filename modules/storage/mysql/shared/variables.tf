


variable "tenant_id" {
  description = "The ID of the tenant"
  type        = string
}


locals {
  database_name = "wp_${replace(var.tenant_id, "-", "_")}"
}