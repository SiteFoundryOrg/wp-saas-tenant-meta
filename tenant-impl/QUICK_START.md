# Terragrunt 快速開始指南

## ⚡ 最快速部署

```bash
# 1. 設定 tenant_id
export TF_VAR_tenant_id="your-tenant-id-here"
# 或編輯 terragrunt.hcl 中的 tenant_id

# 2. 部署所有層（按順序）
cd 01-foundation && terragrunt init && terragrunt apply
cd ../02-infrastructure && terragrunt init && terragrunt apply
cd ../03-application && terragrunt init && terragrunt apply
```

## 📋 基本命令

| 操作 | 命令 |
|------|------|
| 初始化 | `terragrunt init` |
| 規劃 | `terragrunt plan` |
| 應用 | `terragrunt apply` |
| 銷毀 | `terragrunt destroy` |
| 輸出 | `terragrunt output` |
| 驗證 | `terragrunt validate` |
| 刷新 | `terragrunt refresh` |

## 🗂️ 目錄結構

```
tenant-impl/
├── terragrunt.hcl          # 根配置（修改 tenant_id 這裡）
├── example.tfvars          # 變數範例
├── 01-foundation/          # 基礎層（資料庫、S3、EFS）
├── 02-infrastructure/      # 基礎設施層（K8s、EFS on K8s）
└── 03-application/          # 應用層（WordPress、路由）
```

## 🔑 重要配置

### 修改 Tenant ID

**方法 1**: 編輯 `terragrunt.hcl`
```hcl
locals {
  tenant_id = "your-tenant-id-here"  # 修改這裡
}
```

**方法 2**: 使用環境變數
```bash
export TF_VAR_tenant_id="your-tenant-id-here"
```

### 修改其他變數

編輯 `terragrunt.hcl` 中的 `inputs` 區塊：

```hcl
inputs = {
  tenant_config = {
    tenant_id   = local.tenant_id
    environment = "production"  # 修改這裡
  }
  # ... 其他配置
}
```

## 🚨 常見問題

### Q: 找不到 terragrunt.hcl？
**A**: 確保在正確的目錄（01-foundation, 02-infrastructure, 或 03-application）

### Q: State 鎖定錯誤？
**A**: 等待其他操作完成，或使用 `terragrunt force-unlock <LOCK_ID>`

### Q: 如何只更新某一層？
**A**: 進入該層目錄，執行 `terragrunt plan` 和 `terragrunt apply`

### Q: 如何查看輸出？
**A**: 在對應層目錄執行 `terragrunt output`

## 📖 更多資訊

- 詳細使用說明: [TERRAGRUNT_USAGE.md](./TERRAGRUNT_USAGE.md)
- 配置範例: [USAGE_EXAMPLES.md](./USAGE_EXAMPLES.md)
- 架構說明: [README.md](./README.md)

