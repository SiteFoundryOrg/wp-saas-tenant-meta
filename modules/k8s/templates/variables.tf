variable "name" {
  description = "Name of the job"
  type        = string
}

variable "namespace" {
  description = "Namespace of the job"
  type        = string
}

variable "schedule" {
  description = "Schedule of the job"
  type        = string
}

variable "container_name" {
  description = "Name of the container"
  type        = string
}

variable "image" {
  description = "Image of the job"
  type        = string
}

variable "shell_script_path" {
  description = "Path to the shell script"
  type        = string
}