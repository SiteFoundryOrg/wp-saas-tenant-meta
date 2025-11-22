output "pv_name" {
  description = "Name of the dynamically created PersistentVolume (created by EFS CSI driver)"
  value       = kubernetes_persistent_volume_claim.efs_pvc.spec[0].volume_name
}

output "pvc_name" {
  description = "Name of the created PersistentVolumeClaim"
  value       = kubernetes_persistent_volume_claim.efs_pvc.metadata[0].name
}

output "storage_class_name" {
  description = "Name of the storage class"
  value       = var.storage_class_name
}

output "storage_size" {
  description = "Storage size requested by the PVC (nominal value for EFS)"
  value       = var.storage_size
}