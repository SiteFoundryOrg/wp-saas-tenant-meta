

resource "kubernetes_persistent_volume_claim" "efs_pvc" {
  metadata {
    name      = var.pvc_name
    namespace = var.namespace
    labels = {
      tenant-id    = var.tenant_id
      storage-type = "efs"
    }
    annotations = merge(
      var.pvc_annotations,
      {
        "efs.csi.aws.com/auto-created" = "true"
      }
    )
  }

  spec {
    access_modes       = ["ReadWriteMany"]
    storage_class_name = module.storage-class.storage_class_name

    resources {
      requests = {
        storage = var.storage_size
      }
    }
  }

  lifecycle {
    # 防止意外刪除時 PV 被保留，可視需求開啟
    prevent_destroy = false
  }
}
