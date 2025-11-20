variable "tenant_id" {
  description = "Unique identifier for the tenant"
  type        = string
}

variable "namespace" {
  description = "Kubernetes namespace for the PVC"
  type        = string
}

variable "storage_class_name" {
  description = "Name of the storage class (use empty string for default, or custom class name)"
  type        = string
  default     = "efs-sc"
}

variable "reclaim_policy" {
  description = "PV reclaim policy: Retain or Delete"
  type        = string
  default     = "Retain"
  
  validation {
    condition     = contains(["Retain", "Delete"], var.reclaim_policy)
    error_message = "Reclaim policy must be either 'Retain' or 'Delete'."
  }
}

variable "pvc_annotations" {
  description = "Annotations for the PVC"
  type        = map(string)
  default     = {}
}

variable "storage_size" {
  description = "Storage size requested by the PVC (nominal value for EFS, actual storage is elastic)"
  type        = string
  default     = "1Gi"
}