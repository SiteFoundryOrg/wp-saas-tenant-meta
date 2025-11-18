# K8s Environment Module

此 module 為每個 WordPress SaaS 租戶創建獨立且隔離的 Kubernetes 運行環境。

## 設計原則

⭐ **遵循 Terraform 純粹性原則**：
- 此 module **不包含任何 tier 或業務邏輯判斷**
- 所有配置值都是明確傳入的參數
- Business logic layer 負責計算資源配置，Terraform 負責執行

## 功能特性

### 1. **Namespace 隔離**
- 為每個租戶創建獨立的 namespace
- 支援自定義 labels 和 annotations

### 2. **Resource Quota**
管理租戶的資源配額，包括：
- CPU 和記憶體的 request 和 limit
- 儲存空間（persistent 和 ephemeral）
- Pod 數量限制
- Service（LoadBalancer/NodePort）數量
- ConfigMap 和 Secret 數量

### 3. **Limit Range**
設定容器和 Pod 的預設資源限制：
- Container 層級的預設值、最大值、最小值
- Pod 層級的資源限制
- PVC 儲存大小限制

### 4. **Network Policy**
實現租戶間的網路隔離：
- 預設拒絕所有 ingress 流量
- 允許同一 namespace 內的通訊
- 允許訪問 DNS（kube-system）
- 可選：允許 ingress controller 訪問

### 5. **RBAC**
- 為租戶創建專用的 Service Account
- 定義 Role 限制租戶權限
- RoleBinding 綁定 SA 和 Role

### 6. **Pod Security**
- 設定 Pod Security Admission 標準
- 支援 privileged / baseline / restricted 三種級別

### 7. **Priority Class（可選）**
- 為 Pod 設定優先級
- 在資源緊張時決定調度優先順序

## 使用範例

### 基本使用

```hcl
module "k8s_environment" {
  source = "../modules/k8s/environment"

  # 基本配置
  tenant_id      = "tenant-abc123"
  namespace_name = "wp-tenant-abc123"
  environment    = "production"

  # 可選：自定義 labels（由 business logic 決定）
  labels = {
    "tier"        = "growth"
    "cost-center" = "growth-tier"
  }

  # Resource Quota（由 business logic 計算後傳入）
  cpu_request    = "2000m"
  cpu_limit      = "4000m"
  memory_request = "4Gi"
  memory_limit   = "8Gi"
  storage_request = "100Gi"

  # 資源數量限制
  max_pods             = 20
  max_pvc_count        = 5
  max_services         = 10
  max_loadbalancers    = 1

  # Container 預設值
  container_default_cpu_limit    = "500m"
  container_default_memory_limit = "512Mi"

  # Container 最大值
  container_max_cpu    = "2000m"
  container_max_memory = "4Gi"

  # Network Policy
  enable_network_policy = true
  allow_ingress         = true
  ingress_namespace     = "ingress-nginx"

  # Pod Security
  pod_security_standard = "baseline"
}
```

### 小型租戶配置範例

```hcl
module "k8s_environment_small" {
  source = "../modules/k8s/environment"

  tenant_id      = "tenant-001"
  namespace_name = "wp-tenant-001"

  # 小型資源配置
  cpu_request    = "500m"
  cpu_limit      = "1000m"
  memory_request = "1Gi"
  memory_limit   = "2Gi"
  storage_request = "20Gi"

  max_pods          = 10
  max_pvc_count     = 3
  max_services      = 5
  max_loadbalancers = 1

  container_default_cpu_limit    = "250m"
  container_default_memory_limit = "256Mi"
  container_max_cpu              = "1000m"
  container_max_memory           = "2Gi"

  enable_network_policy = true
  pod_security_standard = "baseline"
}
```

### 大型租戶配置範例（含 Priority Class）

```hcl
module "k8s_environment_large" {
  source = "../modules/k8s/environment"

  tenant_id      = "tenant-002"
  namespace_name = "wp-tenant-002"

  # 大型資源配置
  cpu_request    = "4000m"
  cpu_limit      = "8000m"
  memory_request = "8Gi"
  memory_limit   = "16Gi"
  storage_request = "200Gi"

  ephemeral_storage_request = "40Gi"
  ephemeral_storage_limit   = "80Gi"

  max_pods          = 50
  max_pvc_count     = 15
  max_services      = 20
  max_loadbalancers = 3

  container_default_cpu_limit    = "2000m"
  container_default_memory_limit = "2Gi"
  container_max_cpu              = "8000m"
  container_max_memory           = "16Gi"

  # 啟用 Priority Class（高優先級）
  create_priority_class = true
  priority_value        = 50000
  preemption_policy     = "PreemptLowerPriority"

  enable_network_policy = true
  pod_security_standard = "restricted"
}
```

## 變數說明

### 必填變數

| 變數 | 類型 | 說明 |
|------|------|------|
| `tenant_id` | string | 租戶唯一識別碼 |
| `namespace_name` | string | Kubernetes namespace 名稱 |
| `cpu_request` | string | CPU request 配額 |
| `cpu_limit` | string | CPU limit 配額 |
| `memory_request` | string | Memory request 配額 |
| `memory_limit` | string | Memory limit 配額 |
| `storage_request` | string | Storage 配額 |

### 選填變數

詳見 `variables.tf` 文件，包含：
- Resource Quota 相關配置
- Limit Range 配置
- Network Policy 配置
- Security 配置
- Priority Class 配置

## Outputs

- `namespace_name` - 創建的 namespace 名稱
- `namespace_id` - Namespace ID
- `service_account_name` - Service Account 名稱
- `resource_quota_name` - Resource Quota 名稱
- `limit_range_name` - Limit Range 名稱
- `priority_class_name` - Priority Class 名稱（如果創建）
- `network_policies` - 創建的 Network Policy 列表
- `resource_limits` - 資源限制摘要

## 與其他 Modules 整合

```hcl
# 1. 先創建 K8s environment
module "k8s_environment" {
  source = "../modules/k8s/environment"
  
  tenant_id      = var.tenant_id
  namespace_name = "wp-tenant-${var.tenant_id}"
  
  # 所有配置值由 business logic 計算
  cpu_request    = var.cpu_request
  cpu_limit      = var.cpu_limit
  memory_request = var.memory_request
  memory_limit   = var.memory_limit
  storage_request = var.storage_request
  
  max_pods = var.max_pods
  # ...
}

# 2. 在該 namespace 中部署 WordPress
module "wordpress_deployment" {
  source = "../modules/wordpress"
  
  namespace = module.k8s_environment.namespace_name
  # ...
}
```

## 安全注意事項

1. **Network Policy**: 預設啟用嚴格的網路隔離
2. **Pod Security**: 建議使用 `baseline` 或 `restricted` 標準
3. **Service Account Token**: 預設不自動掛載（`automount_sa_token = false`）
4. **RBAC**: 僅授予必要的最小權限

## 測試

```bash
# 初始化
terraform init

# 驗證配置
terraform validate

# 查看計劃
terraform plan

# 應用配置
terraform apply

# 驗證創建的資源
kubectl get namespace <namespace-name>
kubectl get resourcequota -n <namespace-name>
kubectl get limitrange -n <namespace-name>
kubectl get networkpolicy -n <namespace-name>
```

## 參考資料

- [Kubernetes Resource Quotas](https://kubernetes.io/docs/concepts/policy/resource-quotas/)
- [Limit Ranges](https://kubernetes.io/docs/concepts/policy/limit-range/)
- [Network Policies](https://kubernetes.io/docs/concepts/services-networking/network-policies/)
- [Pod Security Admission](https://kubernetes.io/docs/concepts/security/pod-security-admission/)
- [Pod Priority and Preemption](https://kubernetes.io/docs/concepts/scheduling-eviction/pod-priority-preemption/)
