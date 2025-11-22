variable "tenant_id" {
  description = "Unique identifier for the tenant"
  type        = string
}

variable "namespace" {
  description = "Kubernetes namespace for the PVC"
  type        = string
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

variable "efs_file_system_id" {
  description = "The ID of the EFS file system"
  type        = string
}

variable "uid" {
  description = "UID of the EFS file system"
  type        = string
}

variable "gid" {
  description = "GID of the EFS file system"
  type        = string
}

variable "pvc_name" {
  description = "Name of the PVC to create"
  type        = string
}

variable "storage_class_name" {
  description = "Name of the storage class to create"
  type        = string
}