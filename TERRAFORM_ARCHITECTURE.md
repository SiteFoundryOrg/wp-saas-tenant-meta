# Terraform Module Architecture for Tenant Runtime

> Infrastructure-as-Code 架構規劃，用於動態部署和管理多租戶 WordPress 環境

## 概述

本文檔定義了使用 Terraform + Terragrunt 來管理多租戶 WordPress SaaS 平台的基礎設施架構。每個租戶（tenant）的網站資源會被隔離管理，並使用統一的 Terraform modules，通過 Terragrunt 進行狀態隔離和配置管理。

---

## 🎯 核心設計原則

### ⭐️ Terraform 純粹性原則

**重要：Terraform modules 必須保持純粹的 infrastructure provisioning 職責**

```
❌ 錯誤做法：在 Terraform 中判斷 tier
variable "tier" {
  type = string
}

resource "kubernetes_deployment" "app" {
  replicas = var.tier == "pro" ? 3 : 1  # ❌ 不要這樣做
}

✅ 正確做法：控制平面計算，Terraform 執行
variable "replicas" {
  type = number
}

resource "kubernetes_deployment" "app" {
  replicas = var.replicas  # ✅ 直接使用明確的值
}
```

### 責任分離

| 層級 | 職責 | 範例 |
|------|------|------|
| **控制平面** | - 接收用戶請求<br>- 根據 tier 計算資源配置<br>- 生成 Terragrunt 配置<br>- 執行 Terraform | `if tier == "pro" { cpu = "2000m" }` |
| **Terragrunt** | - State 管理<br>- Backend 配置<br>- 變數注入 | 傳遞控制平面計算好的值 |
| **Terraform** | - 純粹的資源創建<br>- 不含業務邏輯<br>- 不含條件判斷 | `cpu_limit = var.cpu_limit` |

---

## 核心設計理念

### 1. 狀態隔離策略
- **每個租戶一個獨立的 Terraform state**
- 所有 state 存儲在共享的 S3 bucket（或 S3-compatible storage）
- 使用不同的 **state key** 來區分不同租戶
- 通過 Terragrunt 自動生成 backend 配置

### 2. Module 重用性與純粹性 ⭐️
- **Terraform modules 專注於 infrastructure provisioning**
- **不在 Terraform 內部進行 tier 判斷或 if/else 邏輯**
- 所有配置差異（資源大小、功能開關）由控制平面或 Terragrunt 層決定
- Terraform modules 接收明確的變數值，直接執行資源創建

### 3. 責任分層
```
控制平面 (Control Plane)
    ↓ 根據 tier 計算資源配置
Terragrunt 配置層
    ↓ 注入明確的變數值
Terraform Modules
    ↓ 純粹的資源 provisioning
Infrastructure Resources
```

### 4. Runtime Apply 流程
- 控制平面（Control Plane）負責觸發 tenant 的 infrastructure 變更
- 控制平面根據 tier 計算出具體的資源配置值
- 使用 Terragrunt 動態注入租戶特定的配置（已計算好的明確值）
- 支援 tenant 的創建、更新、刪除操作

---

## 目錄結構

```
wp-saas-tenant-meta/
├── modules/                          # 可重用的 Terraform modules
│   ├── tenant-site/                 # 單一租戶網站的完整資源
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── README.md
│   ├── wordpress-deployment/        # WordPress 容器部署
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── storage/                     # 儲存資源（PVC, S3 bucket 等）
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── database/                    # 資料庫資源（MySQL instance）
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── networking/                  # 網路資源（Ingress, Service, SSL）
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── backup/                      # 備份配置
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
│
├── terragrunt/                      # Terragrunt 配置層
│   ├── terragrunt.hcl              # Root-level 配置
│   ├── _envcommon/                 # 共享的環境配置
│   │   └── tenant-site.hcl
│   └── tenants/                    # 租戶實例配置（runtime 生成）
│       ├── tenant-{id}/            # 由控制平面動態創建
│       │   └── terragrunt.hcl
│       └── .gitkeep
│
├── examples/                        # 範例配置
│   └── tenant-example/
│       └── main.tf
│
└── TERRAFORM_ARCHITECTURE.md       # 本文檔
```

---

## Terragrunt 架構設計

### Root-level terragrunt.hcl

定義全局的 backend 配置和共享變數：

```hcl
# terragrunt/terragrunt.hcl

# Remote state configuration
remote_state {
  backend = "s3"
  
  config = {
    bucket         = "wp-saas-terraform-state"
    key            = "${path_relative_to_include()}/terraform.tfstate"
    region         = "ap-northeast-1"  # 或使用 S3-compatible endpoint
    encrypt        = true
    dynamodb_table = "wp-saas-terraform-locks"  # 用於 state locking
    
    # 如果使用 S3-compatible storage (e.g., MinIO)
    # endpoint                    = "https://s3.example.com"
    # skip_credentials_validation = true
    # skip_metadata_api_check     = true
    # force_path_style           = true
  }
  
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
}

# 全局的 provider 配置
generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
terraform {
  required_version = ">= 1.5.0"
  
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.23"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.11"
    }
  }
}

provider "kubernetes" {
  config_path = "~/.kube/config"  # 或使用環境變數/service account
}

provider "helm" {
  kubernetes {
    config_path = "~/.kube/config"
  }
}
EOF
}

# 共享的 inputs
inputs = {
  platform_namespace = "wp-saas"
  backup_bucket      = "wp-saas-backups"
  monitoring_enabled = true
}
```

### 租戶級別 terragrunt.hcl（動態生成）

每個租戶的配置會在 runtime 時由控制平面生成：

```hcl
# terragrunt/tenants/tenant-{id}/terragrunt.hcl
# 此文件由控制平面動態生成

include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../modules//tenant-site"
}

inputs = {
  # 租戶識別
  tenant_id   = "abc123"
  tenant_name = "customer-website"
  
  # ⭐️ 注意：不傳入 "tier" 變數
  # 控制平面已經根據 tier 計算出以下明確的資源配置值
  
  # 資源配置（已由控制平面根據 tier 計算完成）
  storage_size_gb    = 20
  storage_class      = "standard-ssd"
  db_storage_size_gb = 5
  cpu_limit          = "500m"
  memory_limit       = "1Gi"
  
  # 網域配置
  domain         = "customer-website.wp-saas.tw"
  custom_domains = []  # 自定義域名列表
  
  # 備份配置（已根據 tier 計算）
  backup_schedule  = "0 2 * * 0"  # Weekly at 2 AM Sunday
  backup_retention = 7
  
  # 功能開關
  ssl_enabled        = true
  backup_enabled     = true
  monitoring_enabled = true
}
```

---

## Terraform Modules 規劃

### Module: tenant-site

主要的租戶網站 module，組合所有子 modules：

**modules/tenant-site/main.tf**
```hcl
# ⭐️ 注意：此 module 不包含任何 tier 相關的條件判斷
# 所有資源配置都是明確的變數值，由控制平面或 Terragrunt 層決定

module "database" {
  source = "../database"
  
  tenant_id    = var.tenant_id
  tenant_name  = var.tenant_name
  storage_size = var.db_storage_size_gb  # 明確的值，不在此判斷
  
  db_name     = "wp_${replace(var.tenant_id, "-", "_")}"
  db_user     = var.tenant_id
  db_password = random_password.db_password.result
}

module "storage" {
  source = "../storage"
  
  tenant_id        = var.tenant_id
  storage_size_gb  = var.storage_size_gb
  storage_class    = var.storage_class  # 明確傳入，例如 "standard-ssd" 或 "fast-ssd"
}

module "wordpress_deployment" {
  source = "../wordpress-deployment"
  
  tenant_id   = var.tenant_id
  tenant_name = var.tenant_name
  
  cpu_limit    = var.cpu_limit
  memory_limit = var.memory_limit
  
  db_host     = module.database.host
  db_name     = module.database.name
  db_user     = module.database.user
  db_password = module.database.password
  
  storage_volume_claim = module.storage.pvc_name
}

module "networking" {
  source = "../networking"
  
  tenant_id      = var.tenant_id
  domain         = var.domain
  custom_domains = var.custom_domains
  
  service_name = module.wordpress_deployment.service_name
  ssl_enabled  = var.ssl_enabled
}

# 備份 module：由控制平面決定是否創建（透過 count 傳入 0 或 1）
module "backup" {
  count  = var.backup_enabled ? 1 : 0
  source = "../backup"
  
  tenant_id = var.tenant_id
  
  backup_schedule  = var.backup_schedule
  backup_retention = var.backup_retention
  
  database_config = {
    host     = module.database.host
    name     = module.database.name
    user     = module.database.user
    password = module.database.password
  }
  
  storage_volume = module.storage.pvc_name
}

resource "random_password" "db_password" {
  length  = 32
  special = true
}
```

**modules/tenant-site/variables.tf**
```hcl
# ⭐️ 重要設計原則：
# 1. 此 module 不接受 "tier" 變數
# 2. 所有變數都是明確的資源配置值
# 3. 控制平面負責根據 tier 計算這些值

variable "tenant_id" {
  description = "Unique tenant identifier"
  type        = string
}

variable "tenant_name" {
  description = "Human-readable tenant name"
  type        = string
}

# 資源配置 - 由控制平面根據 tier 計算後傳入
variable "storage_size_gb" {
  description = "Storage size in GB (calculated by control plane based on tier)"
  type        = number
}

variable "storage_class" {
  description = "Storage class: standard-ssd, fast-ssd, etc."
  type        = string
}

variable "db_storage_size_gb" {
  description = "Database storage size in GB"
  type        = number
}

variable "cpu_limit" {
  description = "CPU limit (e.g., 1000m = 1 core)"
  type        = string
}

variable "memory_limit" {
  description = "Memory limit (e.g., 2Gi)"
  type        = string
}

# 網路配置
variable "domain" {
  description = "Primary domain for the site"
  type        = string
}

variable "custom_domains" {
  description = "List of custom domains"
  type        = list(string)
  default     = []
}

# 備份配置
variable "backup_schedule" {
  description = "Backup cron schedule (e.g., '0 2 * * 0' for weekly)"
  type        = string
}

variable "backup_retention" {
  description = "Number of days to retain backups"
  type        = number
}

# 功能開關
variable "ssl_enabled" {
  description = "Enable SSL/TLS"
  type        = bool
  default     = true
}

variable "backup_enabled" {
  description = "Enable automated backups"
  type        = bool
  default     = true
}

variable "monitoring_enabled" {
  description = "Enable monitoring"
  type        = bool
  default     = true
}
```

**modules/tenant-site/outputs.tf**
```hcl
output "tenant_id" {
  value = var.tenant_id
}

output "site_url" {
  value = "https://${var.domain}"
}

output "database_host" {
  value     = module.database.host
  sensitive = true
}

output "database_credentials" {
  value = {
    host     = module.database.host
    name     = module.database.name
    user     = module.database.user
    password = module.database.password
  }
  sensitive = true
}

output "wordpress_admin_url" {
  value = "https://${var.domain}/wp-admin"
}

output "resource_usage" {
  value = {
    storage_gb   = var.storage_size_gb
    cpu_limit    = var.cpu_limit
    memory_limit = var.memory_limit
  }
}
```

---

## Runtime Apply 流程

### 控制平面的職責

控制平面（可能是 Go/Python 服務）需要負責：

1. **租戶創建流程**
   ```
   1. 接收用戶註冊請求（包含 tier 選擇）
   2. 生成 tenant_id
   3. 創建 terragrunt 配置文件
      - 路徑: terragrunt/tenants/tenant-{id}/terragrunt.hcl
      - 內容: 根據 tier 設定資源限制
   4. 執行 terragrunt apply
   5. 儲存 outputs 到資料庫（域名、憑證等）
   6. 返回結果給用戶
   ```

2. **租戶更新流程**（升級/降級 tier）
   ```
   1. 接收升級請求
   2. 更新 terragrunt.hcl 的 inputs
   3. 執行 terragrunt apply
   4. 更新資料庫記錄
   ```

3. **租戶刪除流程**
   ```
   1. 接收刪除請求
   2. 執行 terragrunt destroy
   3. 刪除 state file（可選保留一段時間）
   4. 刪除 terragrunt 配置文件
   5. 更新資料庫狀態
   ```

### 命令範例

```bash
# 初始化租戶
cd terragrunt/tenants/tenant-abc123
terragrunt init

# 預覽變更
terragrunt plan

# 應用變更
terragrunt apply -auto-approve

# 銷毀資源
terragrunt destroy -auto-approve

# 取得 outputs
terragrunt output -json
```

### 控制平面整合範例（偽代碼）

```go
package infrastructure

import (
    "fmt"
    "os/exec"
    "path/filepath"
)

type TenantInfraManager struct {
    terragruntBaseDir string
}

func (m *TenantInfraManager) CreateTenant(tenant *Tenant) error {
    // 1. 生成 terragrunt 配置
    configPath := filepath.Join(
        m.terragruntBaseDir, 
        "tenants", 
        fmt.Sprintf("tenant-%s", tenant.ID),
    )
    
    if err := os.MkdirAll(configPath, 0755); err != nil {
        return err
    }
    
    config := m.generateTerragruntConfig(tenant)
    if err := os.WriteFile(
        filepath.Join(configPath, "terragrunt.hcl"),
        []byte(config),
        0644,
    ); err != nil {
        return err
    }
    
    // 2. 執行 terragrunt apply
    cmd := exec.Command("terragrunt", "apply", "-auto-approve")
    cmd.Dir = configPath
    
    output, err := cmd.CombinedOutput()
    if err != nil {
        return fmt.Errorf("terraform apply failed: %v\n%s", err, output)
    }
    
    // 3. 獲取 outputs
    outputs, err := m.getTerraformOutputs(configPath)
    if err != nil {
        return err
    }
    
    // 4. 更新資料庫
    tenant.SiteURL = outputs["site_url"]
    tenant.AdminURL = outputs["wordpress_admin_url"]
    
    return db.Save(tenant)
}

// ⭐️ 控制平面負責所有 tier 相關的邏輯判斷
func (m *TenantInfraManager) generateTerragruntConfig(tenant *Tenant) string {
    // 根據 tier 計算出明確的資源配置值
    resources := m.calculateResourcesFromTier(tenant.Tier)
    
    return fmt.Sprintf(`
include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../modules//tenant-site"
}

inputs = {
  tenant_id   = "%s"
  tenant_name = "%s"
  
  # 注意：不傳入 tier，只傳入已計算好的明確值
  storage_size_gb    = %d
  storage_class      = "%s"
  db_storage_size_gb = %d
  cpu_limit          = "%s"
  memory_limit       = "%s"
  
  domain         = "%s.wp-saas.tw"
  custom_domains = []
  
  backup_schedule  = "%s"
  backup_retention = %d
  
  ssl_enabled        = true
  backup_enabled     = true
  monitoring_enabled = true
}
`,
        tenant.ID,
        tenant.Name,
        resources.StorageGB,
        resources.StorageClass,
        resources.DBStorageGB,
        resources.CPULimit,
        resources.MemoryLimit,
        tenant.Subdomain,
        resources.BackupSchedule,
        resources.BackupRetention,
    )
}

// 控制平面的 tier 配置計算邏輯
type TierResources struct {
    StorageGB       int
    StorageClass    string
    DBStorageGB     int
    CPULimit        string
    MemoryLimit     string
    BackupSchedule  string
    BackupRetention int
}

func (m *TenantInfraManager) calculateResourcesFromTier(tier string) TierResources {
    // 所有 tier 的條件邏輯都在控制平面處理
    switch tier {
    case "starter":
        return TierResources{
            StorageGB:       20,
            StorageClass:    "standard-ssd",
            DBStorageGB:     5,
            CPULimit:        "500m",
            MemoryLimit:     "1Gi",
            BackupSchedule:  "0 2 * * 0",  // Weekly
            BackupRetention: 7,
        }
    case "growth":
        return TierResources{
            StorageGB:       50,
            StorageClass:    "standard-ssd",
            DBStorageGB:     10,
            CPULimit:        "1000m",
            MemoryLimit:     "2Gi",
            BackupSchedule:  "0 2 * * 0",  // Weekly
            BackupRetention: 7,
        }
    case "pro":
        return TierResources{
            StorageGB:       100,
            StorageClass:    "fast-ssd",
            DBStorageGB:     20,
            CPULimit:        "2000m",
            MemoryLimit:     "4Gi",
            BackupSchedule:  "0 2 * * *",  // Daily
            BackupRetention: 30,
        }
    case "ecommerce":
        return TierResources{
            StorageGB:       200,
            StorageClass:    "fast-ssd",
            DBStorageGB:     50,
            CPULimit:        "4000m",
            MemoryLimit:     "8Gi",
            BackupSchedule:  "0 */6 * * *",  // Every 6 hours
            BackupRetention: 30,
        }
    default:
        // 預設使用 starter tier
        return m.calculateResourcesFromTier("starter")
    }
}
```

---

## 狀態管理策略

### State Key 結構

```
wp-saas-terraform-state/
├── tenants/tenant-abc123/terraform.tfstate
├── tenants/tenant-def456/terraform.tfstate
└── tenants/tenant-ghi789/terraform.tfstate
```

### State Locking

使用 DynamoDB（或類似機制）防止並發修改：

```hcl
dynamodb_table = "wp-saas-terraform-locks"

# Table schema:
# - LockID (String, Primary Key)
# - Info (String)
# - CreatedAt (Number)
```

### State 備份

- 啟用 S3 versioning
- 定期備份到冷儲存
- 保留歷史版本至少 30 天

---

## Tier 配置對照表

| Tier | Storage | Storage Class | DB Storage | CPU | Memory | Backup Schedule | Backup Retention |
|------|---------|---------------|------------|-----|--------|----------------|------------------|
| Starter | 20GB | standard-ssd | 5GB | 500m | 1Gi | Weekly (Sun 2AM) | 7 days |
| Growth | 50GB | standard-ssd | 10GB | 1000m | 2Gi | Weekly (Sun 2AM) | 7 days |
| Pro | 100GB | fast-ssd | 20GB | 2000m | 4Gi | Daily (2AM) | 30 days |
| E-Commerce | 200GB | fast-ssd | 50GB | 4000m | 8Gi | Every 6 hours | 30 days |

⭐️ **重要：** 這些配置值由**控制平面**根據 tier 計算後傳入 Terraform，而不是在 Terraform module 內部進行判斷。

---

## 安全考量

### 1. Credentials 管理
- 資料庫密碼使用 `random_password` 資源自動生成
- Outputs 標記為 `sensitive`
- 考慮整合 HashiCorp Vault 或 AWS Secrets Manager

### 2. State File 安全
- 啟用 S3 加密（SSE-S3 或 SSE-KMS）
- 限制 state bucket 的訪問權限
- State file 包含敏感資訊，務必保護

### 3. RBAC
- 控制平面服務使用專用的 service account
- 限制 Terragrunt 能操作的 Kubernetes namespace
- 不同環境（dev/staging/prod）使用不同的 credentials

---

## 監控與可觀測性

### 需要追蹤的指標

1. **Terraform Apply 成功率**
   - 創建/更新/刪除的成功/失敗次數
   - 執行時間

2. **State Lock 狀態**
   - Lock 持續時間
   - Lock 衝突次數

3. **資源配置追蹤**
   - 每個 tier 的租戶數量
   - 總資源使用量

### 日誌記錄

```go
log.Info("Starting tenant infrastructure creation",
    "tenant_id", tenant.ID,
    "tier", tenant.Tier,
)

// 執行 terragrunt...

log.Info("Tenant infrastructure created successfully",
    "tenant_id", tenant.ID,
    "site_url", outputs["site_url"],
    "duration_seconds", duration,
)
```

---

## 災難恢復

### State 損壞或丟失

1. 從 S3 versioning 恢復
2. 使用 `terraform import` 重建 state
3. 維護一份 state 的離線備份

### 資源漂移（Drift Detection）

定期執行 `terragrunt plan` 檢查實際資源是否與 state 一致：

```bash
# 在 cron job 中執行
for tenant_dir in terragrunt/tenants/*/; do
    cd "$tenant_dir"
    terragrunt plan -detailed-exitcode
    # Exit code 2 表示有 drift
done
```

---

## 效能優化

### 並行化

- 多個租戶的 `terragrunt apply` 可以並行執行
- 使用 worker pool 控制並發數
- 避免 state lock 競爭

### 快取

- Provider plugins 快取
- Terraform module 快取
- 預先下載常用的 Docker images

---

## 測試策略

### 1. Module 測試
使用 Terratest 測試各個 module：

```go
// modules/tenant-site/test/tenant_site_test.go
func TestTenantSiteStarter(t *testing.T) {
    terraformOptions := &terraform.Options{
        TerraformDir: "../examples/tenant-example",
        Vars: map[string]interface{}{
            "tenant_id": "test-123",
            "tier":      "starter",
        },
    }
    
    defer terraform.Destroy(t, terraformOptions)
    terraform.InitAndApply(t, terraformOptions)
    
    siteURL := terraform.Output(t, terraformOptions, "site_url")
    assert.Contains(t, siteURL, "https://")
}
```

### 2. 整合測試
- 在 staging 環境測試完整的創建流程
- 驗證升級/降級 tier 的行為
- 測試刪除和清理流程

---

## 未來擴展

### 多區域支援

控制平面根據用戶選擇或自動偵測決定區域，並傳入明確的 region 參數：

```hcl
# 控制平面計算 region 後傳入
inputs = {
  region               = "tw-north"  # 或 "tw-south", "jp-east"
  kubernetes_cluster   = "k8s-tw-north-prod"
  storage_region       = "tw-north"
}
```

### 藍綠部署

- 使用 Terraform workspace 實現零停機更新
- 支援 A/B testing 不同的 WordPress 版本
- 控制平面決定部署策略，Terraform 執行具體的資源創建

### 自動擴展（Auto-scaling）

⭐️ **遵循純粹性原則：**

```go
// 控制平面監控流量，計算新的資源需求
if currentTraffic > threshold {
    newResources := calculateScaledResources(tenant)
    
    // 更新 terragrunt.hcl 配置
    updateTerragruntConfig(tenant, TierResources{
        CPULimit:    newResources.CPU,    // 例如從 "1000m" → "2000m"
        MemoryLimit: newResources.Memory, // 例如從 "2Gi" → "4Gi"
    })
    
    // 觸發 terraform apply
    applyInfrastructureChanges(tenant)
}
```

Terraform module 本身不含 auto-scaling 邏輯，只是接收新的資源限制值並應用。

---

## 附錄

### 相關工具與資源

- **Terraform**: https://www.terraform.io/
- **Terragrunt**: https://terragrunt.gruntwork.io/
- **Kubernetes Provider**: https://registry.terraform.io/providers/hashicorp/kubernetes
- **Terratest**: https://terratest.gruntwork.io/

### 預估的 Terraform 執行時間

| 操作 | 預估時間 |
|------|---------|
| 首次 apply（新租戶） | 2-5 分鐘 |
| 更新配置（tier 升級） | 1-3 分鐘 |
| Destroy（刪除租戶） | 1-2 分鐘 |

---

**Last Updated:** November 2025  
**Status:** Architecture Planning

