output "job_name" {
  description = "Name of the created proxy job"
  value       = var.name
}

output "job_namespace" {
  description = "Namespace of the created proxy job"
  value       = var.namespace
}

output "target_namespace" {
  description = "Target namespace where the script will be executed"
  value       = var.target_namespace
}
