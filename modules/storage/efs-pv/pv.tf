locals {
  pv_name = "efs-pv-${var.tenant_id}"
}

resource "kubernetes_persistent_volume" "efs_pv" {
  metadata {
    name = local.pv_name
    labels = {
      tenant-id = var.tenant_id
      storage-type = "efs"
    }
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
      }
    }
  }
}