# Terragrunt 使用指南

本專案使用 Terragrunt 來管理 Terraform 配置，簡化 backend 配置和變數管理。

## 📋 目錄結構

```
tenant-impl/
├── terragrunt.hcl          # 根配置（共用設定）
├── example.tfvars          # 變數範例
├── 01-foundation/
│   ├── terragrunt.hcl      # 引用根配置
│   └── *.tf                # Terraform 檔案
├── 02-infrastructure/
│   ├── terragrunt.hcl      # 引用根配置
│   └── *.tf                # Terraform 檔案
└── 03-application/
    ├── terragrunt.hcl      # 引用根配置
    └── *.tf                # Terraform 檔案
```

## 🚀 基本使用

### 1. 前置準備

確保已安裝：
- Terraform (>= 1.0)
- Terragrunt (>= 0.50)

```bash
# 檢查版本
terraform version
terragrunt version
```

### 2. 配置 Tenant ID

編輯根目錄的 `terragrunt.hcl`，修改 `tenant_id`：

```hcl
locals {
  tenant_id = "your-tenant-id-here"  # 修改這裡
  # ...
}
```

或使用環境變數（推薦）：

```bash
export TF_VAR_tenant_id="your-tenant-id-here"
```

### 3. 部署順序

必須按照以下順序部署：

#### Layer 1: Foundation（基礎層）

```bash
cd 01-foundation

# 初始化
terragrunt init

# 規劃變更
terragrunt plan

# 應用變更
terragrunt apply

# 查看輸出
terragrunt output
```

#### Layer 2: Infrastructure（基礎設施層）

```bash
cd ../02-infrastructure

# 初始化
terragrunt init

# 規劃變更
terragrunt plan

# 應用變更
terragrunt apply
```

#### Layer 3: Application（應用層）

```bash
cd ../03-application

# 初始化
terragrunt init

# 規劃變更
terragrunt plan

# 應用變更
terragrunt apply
```

## 🔧 常用命令

### 初始化

```bash
terragrunt init
```

### 規劃變更

```bash
# 基本規劃
terragrunt plan

# 詳細輸出
terragrunt plan -detailed-exitcode

# 輸出到檔案
terragrunt plan -out=tfplan
```

### 應用變更

```bash
# 基本應用
terragrunt apply

# 使用已保存的計劃
terragrunt apply tfplan

# 自動批准（不建議在生產環境使用）
terragrunt apply -auto-approve
```

### 銷毀資源

```bash
# 規劃銷毀
terragrunt plan -destroy

# 執行銷毀
terragrunt destroy
```

### 刷新狀態

```bash
# 刷新狀態但不應用變更
terragrunt refresh

# 刷新並應用
terragrunt apply -refresh-only
```

### 查看輸出

```bash
terragrunt output

# 查看特定輸出
terragrunt output output_name
```

### 驗證配置

```bash
terragrunt validate
```

## 📝 配置說明

### Backend 配置

Terragrunt 會自動生成 `backend.tf`，state 檔案路徑為：

```
s3://wp-saas-tenant-terraform-state/{tenant_id}/{layer}/terraform.tfstate
```

例如：
- Foundation: `s3://wp-saas-tenant-terraform-state/your-tenant-id/foundation/terraform.tfstate`
- Infrastructure: `s3://wp-saas-tenant-terraform-state/your-tenant-id/infrastructure/terraform.tfstate`
- Application: `s3://wp-saas-tenant-terraform-state/your-tenant-id/application/terraform.tfstate`

### Provider 配置

Terragrunt 會自動生成 `provider.tf`，包含：
- AWS provider (us-east-1)
- AWS provider alias "tw" (ap-east-2)

### 變數配置

所有變數都在根目錄的 `terragrunt.hcl` 的 `inputs` 區塊中定義。

可以通過以下方式覆蓋：

1. **修改根 terragrunt.hcl**（影響所有層）
2. **在各層的 terragrunt.hcl 中添加 inputs**（僅影響該層）

例如，在 `01-foundation/terragrunt.hcl` 中：

```hcl
include "root" {
  path = find_in_parent_folders("terragrunt.hcl")
}

# 覆蓋特定變數
inputs = {
  storage_config = {
    db_type = "dedicated"
    # ... 其他配置
  }
}
```

## 🔄 工作流程範例

### 完整部署流程

```bash
# 1. 設定 tenant_id
export TF_VAR_tenant_id="1afcbad5-69b4-4055-9e0b-9dffa156aa23"

# 2. 部署 Foundation
cd tenant-impl/01-foundation
terragrunt init
terragrunt plan
terragrunt apply

# 3. 部署 Infrastructure
cd ../02-infrastructure
terragrunt init
terragrunt plan
terragrunt apply

# 4. 部署 Application
cd ../03-application
terragrunt init
terragrunt plan
terragrunt apply
```

### 僅更新應用層

```bash
cd tenant-impl/03-application
terragrunt plan
terragrunt apply
```

### 查看所有層的狀態

```bash
# Foundation
cd tenant-impl/01-foundation
terragrunt output

# Infrastructure
cd ../02-infrastructure
terragrunt output

# Application
cd ../03-application
terragrunt output
```

## 🛠️ 進階用法

### 使用不同的變數檔案

雖然 Terragrunt 主要從 `inputs` 讀取變數，但也可以使用 `-var-file`：

```bash
terragrunt plan -var-file=../example.tfvars
```

### 並行執行（不建議）

Terragrunt 預設會並行執行，但由於層級間有依賴關係，建議按順序執行。

如需強制順序執行：

```bash
terragrunt run-all plan --terragrunt-non-interactive
terragrunt run-all apply --terragrunt-non-interactive
```

### 使用環境變數

```bash
# 設定 AWS 認證
export AWS_ACCESS_KEY_ID="your-key"
export AWS_SECRET_ACCESS_KEY="your-secret"
export AWS_DEFAULT_REGION="us-east-1"

# 設定 Terraform 變數
export TF_VAR_tenant_id="your-tenant-id"
```

### 調試模式

```bash
# 詳細日誌
terragrunt plan --terragrunt-log-level debug

# 顯示生成的檔案
terragrunt plan --terragrunt-debug
```

## ⚠️ 注意事項

1. **依賴順序**: 必須按照 Foundation → Infrastructure → Application 的順序部署
2. **State 管理**: 每層有獨立的 state 檔案，確保 S3 bucket 存在且有適當權限
3. **Tenant ID**: 確保 `tenant_id` 在所有層中一致
4. **變數覆蓋**: 在子層覆蓋變數時要小心，確保不會破壞依賴關係
5. **Backend 配置**: Terragrunt 會自動生成 `backend.tf`，不要手動編輯

## 🔍 故障排除

### 問題：找不到父 terragrunt.hcl

**錯誤**: `Error: Could not find a terragrunt.hcl file in any of the parent folders`

**解決**: 確保在正確的目錄結構中，根目錄有 `terragrunt.hcl`

### 問題：State 鎖定

**錯誤**: `Error acquiring the state lock`

**解決**: 
```bash
# 查看鎖定資訊
aws dynamodb get-item --table-name terraform-state-lock --key '{"LockID":{"S":"..."}}'

# 強制解鎖（謹慎使用）
terragrunt force-unlock <LOCK_ID>
```

### 問題：Provider 版本不匹配

**錯誤**: `Provider version constraints`

**解決**: 檢查 `provider.tf` 中的版本要求，確保與 Terraform 版本兼容

### 問題：變數未定義

**錯誤**: `Variable not defined`

**解決**: 檢查 `terragrunt.hcl` 的 `inputs` 區塊，確保所有必需的變數都已定義

## 📚 相關資源

- [Terragrunt 官方文檔](https://terragrunt.gruntwork.io/docs/)
- [Terraform 官方文檔](https://www.terraform.io/docs)
- [AWS Provider 文檔](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)

## 🆚 Terragrunt vs Terraform

### 使用 Terragrunt 的優勢

1. **自動 Backend 配置**: 無需手動指定 state 路徑
2. **統一變數管理**: 在一個地方管理所有變數
3. **自動 Provider 生成**: 減少重複配置
4. **更好的組織結構**: 支援 DRY (Don't Repeat Yourself) 原則

### 何時使用純 Terraform

- 簡單的單一環境部署
- 不需要複雜的 state 管理
- 團隊不熟悉 Terragrunt

## 💡 最佳實踐

1. **版本控制**: 將所有 `terragrunt.hcl` 檔案納入版本控制
2. **環境變數**: 敏感資訊（如密碼）使用環境變數或 Secrets Manager
3. **定期備份**: 定期備份 S3 中的 state 檔案
4. **Code Review**: 所有變更都應該經過 code review
5. **測試環境**: 先在測試環境驗證變更，再部署到生產環境

