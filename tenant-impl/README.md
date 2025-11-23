# Tenant Implementation - Layered Architecture

本目錄已重構為三層架構，支援獨立部署和長期資料保留。

## 🚀 快速開始

### 使用 Terragrunt（推薦）

本專案已配置 Terragrunt，可自動管理 backend 和變數配置。

**詳細使用說明請參考**: [TERRAGRUNT_USAGE.md](./TERRAGRUNT_USAGE.md)

**快速部署**:

```bash
# 1. 設定 tenant_id（編輯 terragrunt.hcl 或使用環境變數）
export TF_VAR_tenant_id="your-tenant-id"

# 2. 部署 Foundation
cd 01-foundation
terragrunt init
terragrunt apply

# 3. 部署 Infrastructure
cd ../02-infrastructure
terragrunt init
terragrunt apply

# 4. 部署 Application
cd ../03-application
terragrunt init
terragrunt apply
```

### 使用純 Terraform

如果您偏好使用純 Terraform，請參考下方的「部署順序」章節。

## 架構說明

### Layer 1: Foundation（長期保留，Production-ready）
**位置**: `01-foundation/`

包含客戶資料的核心資源，不可刪除重建：
- **database.tf** - MySQL 資料庫（RDS 或 shared DB）
- **s3.tf** - S3 bucket（媒體儲存）
- **efs-core.tf** - AWS EFS 檔案系統

**特性**:
- 所有資源都是 production-ready
- 測試者資料可直接轉為正式客戶，無需遷移
- 已移除 "stg" 字眼，確保長期保存

### Layer 2: Infrastructure（穩定，可重建）
**位置**: `02-infrastructure/`

Kubernetes 基礎設施：
- **k8s.tf** - K8s namespace, ResourceQuota, LimitRange, NetworkPolicy
- **efs-k8s.tf** - EFS on K8s（StorageClass, PVC）

**依賴**: Layer 1（透過 terraform_remote_state 讀取）

### Layer 3: Application（頻繁更新）
**位置**: `03-application/`

應用層資源：
- **routing.tf** - Ingress 路由
- **wordpress.tf** - WordPress Helm deployment
- **bastion-proxy.tf** - MySQL 連線代理

**依賴**: Layer 1, Layer 2（透過 terraform_remote_state 讀取）

## 部署順序

### 1. Foundation Layer（一次性，長期保留）

```bash
cd 01-foundation

# 初始化（需要指定 tenant_id）
terraform init -backend-config="key=YOUR_TENANT_ID/foundation/terraform.tfstate"

# 規劃
terraform plan -var-file=../example.tfvars

# 部署
terraform apply -var-file=../example.tfvars
```

### 2. Infrastructure Layer（依賴 Foundation）

```bash
cd 02-infrastructure

# 初始化
terraform init -backend-config="key=YOUR_TENANT_ID/infrastructure/terraform.tfstate"

# 規劃
terraform plan -var-file=../example.tfvars

# 部署
terraform apply -var-file=../example.tfvars
```

### 3. Application Layer（依賴 Foundation + Infrastructure）

```bash
cd 03-application

# 初始化
terraform init -backend-config="key=YOUR_TENANT_ID/application/terraform.tfstate"

# 規劃
terraform plan -var-file=../example.tfvars

# 部署
terraform apply -var-file=../example.tfvars
```

## 變數檔案

所有層級共用同一個 `example.tfvars` 檔案，但每層只使用需要的變數：

- **Foundation**: `tenant_config`, `storage_config`, `provider_config`, `network_config`
- **Infrastructure**: `tenant_config`, `k8s_resources`, `storage_config.efs_reclaim_policy`, `provider_config.kube_config_path`
- **Application**: `tenant_config`, `routing_config`, `provider_config.kube_config_path`

## State 管理

每層有獨立的 Terraform state：
- `YOUR_TENANT_ID/foundation/terraform.tfstate`
- `YOUR_TENANT_ID/infrastructure/terraform.tfstate`
- `YOUR_TENANT_ID/application/terraform.tfstate`

所有 state 存儲在 `wp-saas-tenant-terraform-state` S3 bucket（已移除 "stg" 字眼）。

## 層級間資料傳遞

使用 `terraform_remote_state` data source 在層級間傳遞資料：

- **Infrastructure** 讀取 **Foundation** 的 `efs_id`
- **Application** 讀取 **Foundation** 的 `database`, `s3_storage`, `efs_id`
- **Application** 讀取 **Infrastructure** 的 `kubernetes.namespace`, `efs_pvc_name`, `efs_storage_class_name`

## 測試策略

1. 測試者使用 **Foundation Layer**（production-ready 資料庫和 S3）
2. 可以獨立更新 **Application Layer** 進行測試
3. 測試完成後，Foundation 資料直接保留，無需遷移
4. 測試者轉為正式客戶時，只需確保 Application Layer 配置正確

## 重要變更

### 移除 "stg" 字眼
- S3 bucket 名稱：`wp-saas-stg-tenant-media-store` → `wp-saas-tenant-media-store`
- Terraform state bucket：`wp-saas-stg-tenant-terraform-state` → `wp-saas-tenant-terraform-state`

### 分層好處
1. **獨立部署**: 可以只更新 Application Layer，不影響 Foundation
2. **資料保留**: Foundation Layer 長期保留，測試者可直接轉為客戶
3. **風險降低**: 應用層錯誤不會影響基礎設施和資料
4. **靈活測試**: 可以在不影響資料的情況下測試應用配置

## 注意事項

1. **使用 Terragrunt**: 推薦使用 Terragrunt，它會自動處理 backend 配置和變數管理
2. **Backend 配置**: 如果使用純 Terraform，需要在 `terraform init` 時使用 `-backend-config` 指定 key
3. **依賴順序**: 必須按照 Foundation → Infrastructure → Application 的順序部署
4. **State 讀取**: 確保上層 state 已存在，下層才能正確讀取
5. **變數傳遞**: 某些變數（如 `k8s_resources`）只在特定層級需要，但可以安全地傳入所有層級

## 📚 相關文件

- [Terragrunt 使用指南](./TERRAGRUNT_USAGE.md) - 詳細的 Terragrunt 使用說明
- [使用範例](./USAGE_EXAMPLES.md) - 不同場景的配置範例

