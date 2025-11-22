# Basic Tenant Configuration
variable "tenant_config" {
  type = object({
    tenant_id   = string
    environment = string
  })
  description = "Basic tenant configuration"
}

# Kubernetes Resource Configuration
variable "k8s_resources" {
  type = object({
    # Resource Quota
    cpu_request     = string
    cpu_limit       = string
    memory_request  = string
    memory_limit    = string
    storage_request = string

    # Resource Count Limits
    max_pods          = number
    max_pvc_count     = number
    max_services      = number
    max_loadbalancers = number
    max_nodeports     = number
    max_configmaps    = number
    max_secrets       = number

    # Container Default Limits
    container_default_cpu_limit      = string
    container_default_cpu_request    = string
    container_default_memory_limit   = string
    container_default_memory_request = string

    # Container Max/Min Limits
    container_max_cpu    = string
    container_max_memory = string
    container_min_cpu    = string
    container_min_memory = string

    # Pod Max/Min Limits
    pod_max_cpu    = string
    pod_max_memory = string

    # PVC Limits
    pvc_max_storage = string
    pvc_min_storage = string

    # Network Policy
    enable_network_policy = bool
    allow_ingress         = bool

    # Security
    pod_security_standard = string
    automount_sa_token    = bool

    # Priority Class
    create_priority_class = bool
  })
  description = "Kubernetes environment resource configuration"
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

locals {
  url_regex = "^[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(\\.[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+$"
}

# Routing Configuration
variable "routing_config" {
  type = object({
    domain = string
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

variable "network_config" {
  type = object({
    vpc_name = string
  })
  description = "Network configuration"
}