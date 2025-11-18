# Outputs for K8s Environment Module

output "namespace_name" {
  description = "The name of the created namespace"
  value       = kubernetes_namespace.tenant.metadata[0].name
}

output "namespace_id" {
  description = "The ID of the created namespace"
  value       = kubernetes_namespace.tenant.id
}

output "service_account_name" {
  description = "The name of the tenant service account"
  value       = kubernetes_service_account.tenant.metadata[0].name
}

output "resource_quota_name" {
  description = "The name of the resource quota"
  value       = kubernetes_resource_quota.tenant.metadata[0].name
}

output "limit_range_name" {
  description = "The name of the limit range"
  value       = kubernetes_limit_range.tenant.metadata[0].name
}

output "priority_class_name" {
  description = "The name of the priority class (if created)"
  value       = var.create_priority_class ? kubernetes_priority_class.tenant[0].metadata[0].name : null
}

output "network_policies" {
  description = "List of created network policy names"
  value = var.enable_network_policy ? [
    kubernetes_network_policy.deny_all_ingress[0].metadata[0].name,
    kubernetes_network_policy.allow_same_namespace[0].metadata[0].name,
    kubernetes_network_policy.allow_dns[0].metadata[0].name,
    var.allow_ingress ? kubernetes_network_policy.allow_ingress_controller[0].metadata[0].name : null
  ] : []
}

output "tenant_id" {
  description = "Tenant ID for reference"
  value       = var.tenant_id
}

output "resource_limits" {
  description = "Summary of resource limits configured"
  value = {
    cpu_request    = var.cpu_request
    cpu_limit      = var.cpu_limit
    memory_request = var.memory_request
    memory_limit   = var.memory_limit
    storage        = var.storage_request
    max_pods       = var.max_pods
  }
}

