variable "name" {
  description = "Name of the proxy job"
  type        = string
}

variable "service_account_name" {
  description = "Service account name of the proxy job"
  type        = string
}

variable "namespace" {
  description = "Namespace where the proxy job runs"
  type        = string
}

variable "target_namespace" {
  description = "Namespace where the target WordPress pod is located"
  type        = string
}

variable "schedule" {
  description = "Schedule of the proxy job"
  type        = string
}

variable "container_name" {
  description = "Name of the proxy job container"
  type        = string
}

variable "image" {
  description = "Image of the proxy job (should have kubectl)"
  type        = string
}

variable "shell_script_path" {
  description = "Path to the shell script to execute in the target pod"
  type        = string
}

variable "env" {
  description = "Environment variables for the proxy container"
  type        = map(string)
  default     = {}
}

variable "efs_pvc_name" {
  description = "Name of the EFS PVC to mount"
  type        = string
  default     = ""
}

variable "efs_mount_path" {
  description = "Path where EFS should be mounted in the container"
  type        = string
  default     = "/mnt/efs"
}
