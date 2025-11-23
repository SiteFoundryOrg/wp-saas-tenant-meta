variable "efs_file_system_id" {
  description = "The ID of the EFS file system"
  type        = string
}

variable "namespace" {
  description = "The namespace to deploy the EFS proxy"
  type        = string
}

variable "storage_class_name" {
  description = "The name of the storage class to use"
  type        = string
}

resource "kubernetes_manifest" "efs_proxy" {
  manifest = yamldecode(templatefile("${path.module}/manifests/proxy.yaml", {
    namespace = var.namespace
  }))
}


resource "kubernetes_manifest" "efs_pv" {
  manifest = yamldecode(templatefile("${path.module}/manifests/pv.yaml", {
    efs_file_system_id = var.efs_file_system_id
    storage_class_name = var.storage_class_name
    namespace = var.namespace
  }))
}

resource "kubernetes_manifest" "efs_pvc" {
  manifest = yamldecode(templatefile("${path.module}/manifests/pvc.yaml", {
    namespace = var.namespace
  }))
}