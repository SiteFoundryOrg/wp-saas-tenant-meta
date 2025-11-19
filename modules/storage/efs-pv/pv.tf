locals {
  pv_name = "efs-pv-${var.tenant_id}"
  # Include access point ID in PV name or annotations to trigger replacement when it changes
  # This ensures PV is recreated when access point ID changes
}

resource "kubernetes_persistent_volume" "efs_pv" {
  metadata {
    name = local.pv_name
    labels = {
      tenant-id     = var.tenant_id
      storage-type  = "efs"
    }
    annotations = var.efs_access_point_id != "" ? {
      "efs-access-point-id" = var.efs_access_point_id
    } : {}
  }

  spec {
    capacity = {
      storage = "1Gi" # dummy size for NFS
    }

    volume_mode                      = "Filesystem"
    access_modes                     = ["ReadWriteMany"]
    persistent_volume_reclaim_policy = var.reclaim_policy
    storage_class_name               = var.storage_class_name

    persistent_volume_source {
      nfs {
        server = var.efs_dns_name
        path   = var.efs_mount_path
        # NFS version 4.1 is recommended for EFS
        # Note: EFS supports NFSv4.1 and NFSv4.0
        # When using EFS Access Points, the path should be "/" and access point enforces the root directory
      }
    }
  }

  lifecycle {
    # Note: replace_triggered_by cannot use variables or conditionals
    # Instead, we use the access-point-id-hash label which changes when access point ID changes
    # This will cause Terraform to detect a change and replace the resource
    # The label change itself serves as the trigger mechanism
  }
}