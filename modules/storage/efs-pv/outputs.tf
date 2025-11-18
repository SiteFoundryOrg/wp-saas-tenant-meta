output "pv_name" {
  description = "Name of the created PersistentVolume"
  value       = local.pv_name
}

output "pvc_name" {
  description = "Name of the created PersistentVolumeClaim"
  value       = var.pvc_name
}

output "storage_class_name" {
  description = "Name of the storage class"
  value       = var.storage_class_name
}

output "storage_size" {
  description = "Storage size of the PV/PVC"
  value       = "1Gi" # dummy size
}