resource "kubernetes_persistent_volume_claim" "efs_pvc" {
  metadata {
    name      = "efs-pvc-${var.tenant_id}"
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
    storage_class_name = var.storage_class_name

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



# apiVersion: v1
# kind: PersistentVolumeClaim
# metadata:
#   name: wordpress-efs-pvc
#   namespace: default
# spec:
#   accessModes:
#     - ReadWriteMany      # EFS 支援多 Pod 同時掛載
#   storageClassName: efs-sc
#   resources:
#     requests:
#       storage: 5Gi       # EFS 不真正限制容量，只是 Kubernetes API 用
