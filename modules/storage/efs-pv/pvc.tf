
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

  lifecycle {
    # Ensure PVC is replaced when PV is replaced
    # This is critical because PVC's volume_name directly references the PV
    # When PV's NFS server, path, or access point changes, PVC must be replaced to rebind
    # Note: replace_triggered_by can only reference resource IDs, not attributes
    replace_triggered_by = [
      kubernetes_persistent_volume.efs_pv.id
    ]
  }

  depends_on = [
    kubernetes_persistent_volume.efs_pv,
  ]
}