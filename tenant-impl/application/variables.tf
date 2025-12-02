# Basic Tenant Configuration
variable "tenant_config" {
  type = object({
    tenant_id   = string
    environment = string
  })
  description = "Basic tenant configuration"
}

locals {
  url_regex = "^[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(\\.[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+$"
}

# Routing Configuration
variable "routing_config" {
  type = object({
    domain           = string
    customers_domain = string
  })
  description = "Routing configuration"

  validation {
    condition = can(regex(
      local.url_regex,
      var.routing_config.customers_domain
    ))

    error_message = "customers_domain must be a valid domain (e.g. customer.example.com)."
  }
}

# Provider Configuration
variable "provider_config" {
  type = object({
    kube_config_path = string
  })
  description = "Provider connection configuration"
}



variable "bucket_name" {
  type        = string
  description = "The name of the S3 bucket"
}

variable "github_config" {
  type = object({
    personal_access_token = string
  })
  description = "GitHub configuration"
  sensitive   = true
}
