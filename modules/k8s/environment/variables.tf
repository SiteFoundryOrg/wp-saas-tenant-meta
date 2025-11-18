# Variables for K8s Environment Module

# ==========================================
# 基本配置
# ==========================================

variable "tenant_id" {
  description = "Unique tenant identifier"
  type        = string
}

locals {
  namespace_name = "wp-tenant-${var.tenant_id}"
}

variable "environment" {
  description = "Environment (dev, staging, production)"
  type        = string
  default     = "production"
}

variable "labels" {
  description = "Additional labels to apply to the namespace"
  type        = map(string)
  default     = {}
}

variable "annotations" {
  description = "Additional annotations to apply to the namespace"
  type        = map(string)
  default     = {}
}

# ==========================================
# Resource Quota 配置
# ==========================================

variable "cpu_request" {
  description = "Total CPU request quota (e.g., '2000m' = 2 cores)"
  type        = string
}

variable "cpu_limit" {
  description = "Total CPU limit quota"
  type        = string
}

variable "memory_request" {
  description = "Total memory request quota (e.g., '4Gi')"
  type        = string
}

variable "memory_limit" {
  description = "Total memory limit quota"
  type        = string
}

variable "storage_request" {
  description = "Total storage request quota (e.g., '100Gi')"
  type        = string
}

variable "ephemeral_storage_request" {
  description = "Ephemeral storage request quota"
  type        = string
  default     = "10Gi"
}

variable "ephemeral_storage_limit" {
  description = "Ephemeral storage limit quota"
  type        = string
  default     = "20Gi"
}

variable "max_pvc_count" {
  description = "Maximum number of PersistentVolumeClaims"
  type        = number
  default     = 5
}

variable "max_pods" {
  description = "Maximum number of pods"
  type        = number
  default     = 20
}

variable "max_services" {
  description = "Maximum number of services"
  type        = number
  default     = 10
}

variable "max_loadbalancers" {
  description = "Maximum number of LoadBalancer services"
  type        = number
  default     = 1
}

variable "max_nodeports" {
  description = "Maximum number of NodePort services"
  type        = number
  default     = 0
}

variable "max_configmaps" {
  description = "Maximum number of ConfigMaps"
  type        = number
  default     = 20
}

variable "max_secrets" {
  description = "Maximum number of Secrets"
  type        = number
  default     = 20
}

# ==========================================
# Limit Range 配置 - Container 層級
# ==========================================

variable "container_default_cpu_limit" {
  description = "Default CPU limit for containers (if not specified)"
  type        = string
  default     = "500m"
}

variable "container_default_cpu_request" {
  description = "Default CPU request for containers (if not specified)"
  type        = string
  default     = "100m"
}

variable "container_default_memory_limit" {
  description = "Default memory limit for containers (if not specified)"
  type        = string
  default     = "512Mi"
}

variable "container_default_memory_request" {
  description = "Default memory request for containers (if not specified)"
  type        = string
  default     = "128Mi"
}

variable "container_max_cpu" {
  description = "Maximum CPU per container"
  type        = string
  default     = "2000m"
}

variable "container_max_memory" {
  description = "Maximum memory per container"
  type        = string
  default     = "4Gi"
}

variable "container_min_cpu" {
  description = "Minimum CPU per container"
  type        = string
  default     = "10m"
}

variable "container_min_memory" {
  description = "Minimum memory per container"
  type        = string
  default     = "32Mi"
}

# ==========================================
# Limit Range 配置 - Pod 層級
# ==========================================

variable "pod_max_cpu" {
  description = "Maximum CPU per pod"
  type        = string
  default     = "4000m"
}

variable "pod_max_memory" {
  description = "Maximum memory per pod"
  type        = string
  default     = "8Gi"
}

variable "pod_min_cpu" {
  description = "Minimum CPU per pod"
  type        = string
  default     = "10m"
}

variable "pod_min_memory" {
  description = "Minimum memory per pod"
  type        = string
  default     = "32Mi"
}

# ==========================================
# Limit Range 配置 - PVC 層級
# ==========================================

variable "pvc_max_storage" {
  description = "Maximum storage per PVC"
  type        = string
  default     = "100Gi"
}

variable "pvc_min_storage" {
  description = "Minimum storage per PVC"
  type        = string
  default     = "1Gi"
}

# ==========================================
# Network Policy 配置
# ==========================================

variable "enable_network_policy" {
  description = "Enable network policies for tenant isolation"
  type        = bool
  default     = true
}

variable "allow_ingress" {
  description = "Allow ingress traffic from ingress controller"
  type        = bool
  default     = true
}

variable "ingress_namespace" {
  description = "Namespace where ingress controller is running"
  type        = string
  default     = "ingress-nginx"
}

# ==========================================
# Service Account 配置
# ==========================================

variable "automount_sa_token" {
  description = "Automatically mount service account token"
  type        = bool
  default     = false
}

# ==========================================
# Pod Security 配置
# ==========================================

variable "pod_security_standard" {
  description = "Pod Security Standard level (privileged, baseline, restricted)"
  type        = string
  default     = "restricted"

  validation {
    condition     = contains(["privileged", "baseline", "restricted"], var.pod_security_standard)
    error_message = "pod_security_standard must be one of: privileged, baseline, restricted"
  }
}

# ==========================================
# Priority Class 配置
# ==========================================

variable "create_priority_class" {
  description = "Create a priority class for this tenant"
  type        = bool
  default     = false
}

variable "priority_value" {
  description = "Priority value (higher = more important, range: -2147483648 to 1000000000)"
  type        = number
  default     = 1000

  validation {
    condition     = var.priority_value >= -2147483648 && var.priority_value <= 1000000000
    error_message = "priority_value must be between -2147483648 and 1000000000"
  }
}

variable "preemption_policy" {
  description = "Preemption policy (PreemptLowerPriority or Never)"
  type        = string
  default     = "PreemptLowerPriority"

  validation {
    condition     = contains(["PreemptLowerPriority", "Never"], var.preemption_policy)
    error_message = "preemption_policy must be either PreemptLowerPriority or Never"
  }
}

