
# PersistentVolumeClaim - Bound to the PV
resource "kubernetes_persistent_volume_claim" "efs_pvc" {
  metadata {
    name      = var.pvc_name
    namespace = var.namespace
    labels = {
      tenant-id    = var.tenant_id
      storage-type = "efs"
    }
    annotations = var.pvc_annotations
  }

  spec {
    access_modes       = ["ReadWriteMany"]
    storage_class_name = var.storage_class_name
    
    resources {
      requests = {
        storage = "1Gi" # dummy size
      }
    }

    volume_name = kubernetes_persistent_volume.efs_pv.metadata[0].name

    # Selector to ensure this PVC binds to our specific PV
    selector {
      match_labels = {
        tenant-id    = var.tenant_id
        storage-type = "efs"
      }
    }
  }

  depends_on = [
    kubernetes_persistent_volume.efs_pv,
  ]
}