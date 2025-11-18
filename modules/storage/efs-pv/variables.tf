variable "tenant_id" {
  description = "Unique identifier for the tenant"
  type        = string
}

variable "namespace" {
  description = "Kubernetes namespace for the PVC"
  type        = string
}

variable "efs_file_system_id" {
  description = "EFS File System ID (e.g., fs-1234567890abcdef0)"
  type        = string
}

variable "efs_access_point_id" {
  description = "EFS Access Point ID for this tenant"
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

variable "pvc_name" {
  description = "Name for the PersistentVolumeClaim"
  type        = string
}

variable "pvc_annotations" {
  description = "Annotations for the PVC"
  type        = map(string)
  default     = {}
}