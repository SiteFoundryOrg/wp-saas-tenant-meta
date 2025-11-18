module "k8s_env" {
  source = "../modules/k8s/environment"

  # 基本配置
  tenant_id   = var.tenant_config.tenant_id
  environment = var.tenant_config.environment

  # Resource Quota
  cpu_request     = var.k8s_resources.cpu_request
  cpu_limit       = var.k8s_resources.cpu_limit
  memory_request  = var.k8s_resources.memory_request
  memory_limit    = var.k8s_resources.memory_limit
  storage_request = var.k8s_resources.storage_request

  # 資源數量限制
  max_pods          = var.k8s_resources.max_pods
  max_pvc_count     = var.k8s_resources.max_pvc_count
  max_services      = var.k8s_resources.max_services
  max_loadbalancers = var.k8s_resources.max_loadbalancers
  max_nodeports     = var.k8s_resources.max_nodeports
  max_configmaps    = var.k8s_resources.max_configmaps
  max_secrets       = var.k8s_resources.max_secrets

  # Container 預設限制
  container_default_cpu_limit      = var.k8s_resources.container_default_cpu_limit
  container_default_cpu_request    = var.k8s_resources.container_default_cpu_request
  container_default_memory_limit   = var.k8s_resources.container_default_memory_limit
  container_default_memory_request = var.k8s_resources.container_default_memory_request

  # Container 最大/最小限制
  container_max_cpu    = var.k8s_resources.container_max_cpu
  container_max_memory = var.k8s_resources.container_max_memory
  container_min_cpu    = var.k8s_resources.container_min_cpu
  container_min_memory = var.k8s_resources.container_min_memory

  # Pod 最大/最小限制
  pod_max_cpu    = var.k8s_resources.pod_max_cpu
  pod_max_memory = var.k8s_resources.pod_max_memory

  # PVC 限制
  pvc_max_storage = var.k8s_resources.pvc_max_storage
  pvc_min_storage = var.k8s_resources.pvc_min_storage

  # Network Policy
  enable_network_policy = var.k8s_resources.enable_network_policy
  allow_ingress         = var.k8s_resources.allow_ingress

  # Security
  pod_security_standard = var.k8s_resources.pod_security_standard
  automount_sa_token    = var.k8s_resources.automount_sa_token

  # Priority Class
  create_priority_class = var.k8s_resources.create_priority_class
}

# ------------------------------------------
# 3. Kubernetes Environment
# ------------------------------------------
output "kubernetes" {
  description = "Kubernetes environment configuration"
  value = {
    namespace        = module.k8s_env.namespace_name
    service_account  = module.k8s_env.service_account_name
    resource_quota   = module.k8s_env.resource_quota_name
    limit_range      = module.k8s_env.limit_range_name
    priority_class   = module.k8s_env.priority_class_name
    network_policies = module.k8s_env.network_policies
    resource_limits  = module.k8s_env.resource_limits
  }
}