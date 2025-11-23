variable "vpc_id" {
  description = "The ID of the VPC"
  type        = string
}


variable "subnets" {
  description = "The IDs of the subnets"
  type        = list(string)
}

variable "vpc_cidr" {
  description = "The CIDR block of the VPC"
  type        = string
}

variable "tenant_efs_name" {
  description = "The name of the EFS file system"
  type        = string
}

variable "tenant_id" {
  description = "The ID of the tenant"
  type        = string
}

