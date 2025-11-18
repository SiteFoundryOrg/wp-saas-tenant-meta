locals {
  pv_name = "efs-pv-${var.tenant_id}"
  # Volume handle format for static provisioning with access point: [FileSystemId]::[AccessPointId]
  # Note: Using access point requires TLS encryption
  volume_handle = "${var.efs_file_system_id}::${var.efs_access_point_id}"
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
      storage = "1Gi" # dummy size
    }

    volume_mode                      = "Filesystem"
    access_modes                     = ["ReadWriteMany"]
    persistent_volume_reclaim_policy = var.reclaim_policy
    storage_class_name               = var.storage_class_name

    persistent_volume_source {
      csi {
        driver        = "efs.csi.aws.com"
        volume_handle = local.volume_handle
        
        # Optional: Additional volume attributes
        # Note: Using access point requires TLS, so encryptInTransit must be true
        volume_attributes = {
          encryptInTransit = "true"
        }
      }
    }
  }
}