resource "kubernetes_storage_class_v1" "k8s_efs_storage_class" {
  metadata {
    name = var.storage_class_name
  }
  
  storage_provisioner = "efs.csi.aws.com"
  
  parameters = {
    provisioningMode = "efs-ap"
    fileSystemId     = var.efs_file_system_id
    directoryPerms   = "775"
    uid              = var.uid
    gid              = var.gid
    reuseAccessPoint = "true"
  }

  lifecycle {
    create_before_destroy = true
  }
}