variable "tenant_id" {
  description = "Unique identifier for the tenant"
  type        = string
}

variable "namespace" {
  description = "Kubernetes namespace for the PVC"
  type        = string
}

variable "efs_dns_name" {
  description = "EFS File System DNS name (e.g., fs-1234567890abcdef0.efs.region.amazonaws.com)"
  type        = string
}

variable "efs_mount_path" {
  description = "EFS mount path - should be the root directory path from the access point (e.g., /tenant-123)"
  type        = string
}

variable "efs_access_point_id" {
  description = "EFS Access Point ID - used to trigger PV replacement when access point changes"
  type        = string
  default     = ""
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