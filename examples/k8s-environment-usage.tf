# # 範例：如何在 tenant-impl 中使用 K8s Environment Module
# # 
# # ⭐ 重要：此 module 不包含 tier 邏輯
# # 所有配置值應由 business logic layer (控制平面) 計算後傳入

# # ==========================================
# # 範例 1: 小型租戶配置
# # ==========================================
# module "k8s_env_small" {
#   source = "../modules/k8s/environment"

#   # 基本配置
#   tenant_id      = "tenant-001"
#   namespace_name = "wp-tenant-001"
#   environment    = "production"

#   # Resource Quota（由控制平面計算）
#   cpu_request    = "500m"
#   cpu_limit      = "1000m"
#   memory_request = "1Gi"
#   memory_limit   = "2Gi"
#   storage_request = "20Gi"

#   # 資源數量限制
#   max_pods          = 10
#   max_pvc_count     = 3
#   max_services      = 5
#   max_loadbalancers = 1
#   max_nodeports     = 0
#   max_configmaps    = 15
#   max_secrets       = 15

#   # Container 預設限制
#   container_default_cpu_limit    = "250m"
#   container_default_cpu_request  = "100m"
#   container_default_memory_limit = "256Mi"
#   container_default_memory_request = "128Mi"

#   # Container 最大/最小限制
#   container_max_cpu    = "1000m"
#   container_max_memory = "2Gi"
#   container_min_cpu    = "10m"
#   container_min_memory = "32Mi"

#   # Pod 最大/最小限制
#   pod_max_cpu    = "1000m"
#   pod_max_memory = "2Gi"

#   # PVC 限制
#   pvc_max_storage = "20Gi"
#   pvc_min_storage = "1Gi"

#   # Network Policy
#   enable_network_policy = true
#   allow_ingress         = true

#   # Security
#   pod_security_standard = "baseline"
#   automount_sa_token    = false

#   # Priority Class
#   create_priority_class = false
# }

# # ==========================================
# # 範例 2: 中型租戶配置
# # ==========================================
# module "k8s_env_medium" {
#   source = "../modules/k8s/environment"

#   tenant_id      = "tenant-002"
#   namespace_name = "wp-tenant-002"
#   environment    = "production"

#   labels = {
#     "tier" = "growth"
#   }

#   # Resource Quota
#   cpu_request    = "1000m"
#   cpu_limit      = "2000m"
#   memory_request = "2Gi"
#   memory_limit   = "4Gi"
#   storage_request = "50Gi"

#   max_pods          = 20
#   max_pvc_count     = 5
#   max_services      = 10
#   max_loadbalancers = 1

#   # Container 配置
#   container_default_cpu_limit    = "500m"
#   container_default_memory_limit = "512Mi"
#   container_max_cpu              = "2000m"
#   container_max_memory           = "4Gi"

#   # Pod 配置
#   pod_max_cpu    = "2000m"
#   pod_max_memory = "4Gi"

#   # PVC 配置
#   pvc_max_storage = "50Gi"

#   # Network & Security
#   enable_network_policy = true
#   allow_ingress         = true
#   pod_security_standard = "baseline"

#   # 啟用低優先級 Priority Class
#   create_priority_class = true
#   priority_value        = 1000
#   preemption_policy     = "PreemptLowerPriority"
# }

# # ==========================================
# # 範例 3: 大型租戶配置
# # ==========================================
# module "k8s_env_large" {
#   source = "../modules/k8s/environment"

#   tenant_id      = "tenant-003"
#   namespace_name = "wp-tenant-003"
#   environment    = "production"

#   labels = {
#     "tier" = "pro"
#   }

#   # Resource Quota
#   cpu_request    = "2000m"
#   cpu_limit      = "4000m"
#   memory_request = "4Gi"
#   memory_limit   = "8Gi"
#   storage_request = "100Gi"

#   ephemeral_storage_request = "20Gi"
#   ephemeral_storage_limit   = "40Gi"

#   max_pods          = 30
#   max_pvc_count     = 10
#   max_services      = 15
#   max_loadbalancers = 2

#   # Container 配置
#   container_default_cpu_limit    = "1000m"
#   container_default_memory_limit = "1Gi"
#   container_max_cpu              = "4000m"
#   container_max_memory           = "8Gi"

#   # Pod 配置
#   pod_max_cpu    = "4000m"
#   pod_max_memory = "8Gi"

#   # PVC 配置
#   pvc_max_storage = "100Gi"

#   # Network & Security
#   enable_network_policy = true
#   allow_ingress         = true
#   pod_security_standard = "baseline"

#   # 中優先級 Priority Class
#   create_priority_class = true
#   priority_value        = 10000
#   preemption_policy     = "PreemptLowerPriority"
# }

# # ==========================================
# # 範例 4: 超大型租戶配置（高安全性）
# # ==========================================
# module "k8s_env_xlarge" {
#   source = "../modules/k8s/environment"

#   tenant_id      = "tenant-004"
#   namespace_name = "wp-tenant-004"
#   environment    = "production"

#   labels = {
#     "tier"         = "ecommerce"
#     "sla"          = "premium"
#     "backup-tier"  = "high-frequency"
#   }

#   # Resource Quota
#   cpu_request    = "4000m"
#   cpu_limit      = "8000m"
#   memory_request = "8Gi"
#   memory_limit   = "16Gi"
#   storage_request = "200Gi"

#   ephemeral_storage_request = "40Gi"
#   ephemeral_storage_limit   = "80Gi"

#   max_pods          = 50
#   max_pvc_count     = 15
#   max_services      = 20
#   max_loadbalancers = 3
#   max_configmaps    = 50
#   max_secrets       = 50

#   # Container 配置
#   container_default_cpu_limit    = "2000m"
#   container_default_cpu_request  = "500m"
#   container_default_memory_limit = "2Gi"
#   container_default_memory_request = "512Mi"
#   container_max_cpu              = "8000m"
#   container_max_memory           = "16Gi"

#   # Pod 配置
#   pod_max_cpu    = "8000m"
#   pod_max_memory = "16Gi"

#   # PVC 配置
#   pvc_max_storage = "200Gi"

#   # Network & Security
#   enable_network_policy = true
#   allow_ingress         = true
  
#   # 更嚴格的 Pod Security（電商需要更高安全性）
#   pod_security_standard = "restricted"

#   # 高優先級 Priority Class
#   create_priority_class = true
#   priority_value        = 50000
#   preemption_policy     = "PreemptLowerPriority"
# }

# # ==========================================
# # Outputs
# # ==========================================

# output "small_namespace" {
#   value = module.k8s_env_small.namespace_name
# }

# output "medium_namespace" {
#   value = module.k8s_env_medium.namespace_name
# }

# output "large_namespace" {
#   value = module.k8s_env_large.namespace_name
# }

# output "xlarge_namespace" {
#   value = module.k8s_env_xlarge.namespace_name
# }

# output "xlarge_resource_limits" {
#   value = module.k8s_env_xlarge.resource_limits
# }

# output "xlarge_priority_class" {
#   value = module.k8s_env_xlarge.priority_class_name
# }
