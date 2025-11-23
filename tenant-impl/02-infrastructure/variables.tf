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

# Storage Configuration (for EFS reclaim policy)
variable "storage_config" {
  type = object({
    efs_reclaim_policy = optional(string, "Retain")
  })
  description = "Storage configuration for EFS"
}

# Provider Configuration
variable "provider_config" {
  type = object({
    kube_config_path = string
  })
  description = "Provider connection configuration"
}

