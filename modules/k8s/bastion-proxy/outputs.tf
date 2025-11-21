# Outputs for Bastion Proxy Module

output "pod_namespace" {
  description = "Namespace where the pod is deployed"
  value       = kubernetes_pod.mysql_proxy.metadata[0].namespace
}

output "connection_command" {
  description = "Command to connect to the pod"
  value       = "kubectl exec -it ${kubernetes_pod.mysql_proxy.metadata[0].name} -n ${kubernetes_pod.mysql_proxy.metadata[0].namespace} -- bash"
}

output "database_alias" {
  description = "Database alias command available in the pod"
  value       = "db"
}

