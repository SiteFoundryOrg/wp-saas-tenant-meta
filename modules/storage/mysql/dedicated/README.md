# Dedicated MySQL Database Module

此模組用於為單一 tenant 創建獨立的 AWS RDS MySQL 實例。

## 功能特點

- 🔒 **獨立資料庫實例**：每個 tenant 擁有專屬的 RDS instance
- 🔐 **加密支援**：支援靜態加密（使用 KMS）
- 🔄 **自動備份**：可配置的備份保留期
- 📈 **自動擴展**：支援儲存空間自動擴展
- 🌐 **Multi-AZ 支援**：可啟用高可用性部署
- 🏷️ **標籤管理**：自動添加 tenant 相關標籤

## 使用方式

### 基本配置

```hcl
module "mysql-dedicated-db" {
  source = "../modules/storage/mysql/dedicated"
  
  tenant_id       = "2afccad5-69b3-405a-9e0a-9dffa156aa2c"
  vpc_name        = "wp-saas-vpc"
  master_username = "admin"
  master_password = "YourSecurePassword123!"
  
  # 基本配置使用預設值
}
```

### 完整配置

```hcl
module "mysql-dedicated-db" {
  source = "../modules/storage/mysql/dedicated"
  
  tenant_id               = "2afccad5-69b3-405a-9e0a-9dffa156aa2c"
  vpc_name                = "wp-saas-vpc"
  db_instance_class       = "db.t3.small"
  allocated_storage       = 20
  max_allocated_storage   = 100
  engine_version          = "8.0.35"
  master_username         = "admin"
  master_password         = "YourSecurePassword123!"
  backup_retention_period = 7
  multi_az                = false
  skip_final_snapshot     = false
  deletion_protection     = true
  publicly_accessible     = false
  storage_encrypted       = true
  kms_key_id              = "arn:aws:kms:us-east-1:123456789012:key/12345678-1234-1234-1234-123456789012"
  
  tags = {
    Project     = "WordPress SaaS"
    Environment = "production"
  }
}
```

## 輸入變數

| 變數名稱 | 類型 | 預設值 | 必填 | 說明 |
|---------|------|--------|------|------|
| `tenant_id` | string | - | ✅ | Tenant 的唯一識別碼 |
| `vpc_name` | string | - | ✅ | VPC 名稱（用於查找 VPC） |
| `master_password` | string | - | ✅ | 資料庫主密碼 |
| `db_instance_class` | string | `"db.t3.micro"` | ❌ | RDS 實例類型 |
| `allocated_storage` | number | `20` | ❌ | 初始儲存空間 (GB) |
| `max_allocated_storage` | number | `100` | ❌ | 最大儲存空間 (GB) |
| `engine_version` | string | `"8.0"` | ❌ | MySQL 版本 |
| `master_username` | string | `"admin"` | ❌ | 主用戶名稱 |
| `backup_retention_period` | number | `7` | ❌ | 備份保留天數 |
| `multi_az` | bool | `false` | ❌ | 是否啟用 Multi-AZ |
| `skip_final_snapshot` | bool | `false` | ❌ | 刪除時是否跳過最終快照 |
| `deletion_protection` | bool | `true` | ❌ | 是否啟用刪除保護 |
| `publicly_accessible` | bool | `false` | ❌ | 是否可公開存取 |
| `storage_encrypted` | bool | `true` | ❌ | 是否加密儲存 |
| `kms_key_id` | string | `null` | ❌ | KMS 金鑰 ID |
| `tags` | map(string) | `{}` | ❌ | 額外的標籤 |

## 輸出值

| 輸出名稱 | 說明 |
|---------|------|
| `database_name` | 資料庫名稱 |
| `database_endpoint` | 連線端點 (hostname:port) |
| `database_address` | RDS 實例主機名稱 |
| `database_port` | RDS 實例連接埠 |
| `database_arn` | RDS 實例 ARN |
| `database_id` | RDS 實例識別碼 |
| `database_resource_id` | RDS Resource ID |
| `master_username` | 主用戶名稱 (敏感) |
| `master_password` | 主密碼 (敏感) |
| `parameter_group_name` | DB 參數群組名稱 |
| `parameter_group_arn` | DB 參數群組 ARN |

## 資料庫命名規則

- **Database Name**: `wp_{tenant_id}` (將 `-` 替換為 `_`)
- **DB Identifier**: `wp-tenant-{tenant_id}`
- **Final Snapshot ID**: `wp-tenant-{tenant_id}-final-snapshot-{timestamp}`

## 安全性考量

1. **密碼管理**：建議使用 AWS Secrets Manager 或 Parameter Store 管理密碼
2. **網路隔離**：建議將 RDS 放在私有子網路中
3. **加密**：生產環境建議啟用 `storage_encrypted`
4. **備份**：建議設定適當的 `backup_retention_period`
5. **刪除保護**：生產環境建議啟用 `deletion_protection`

## 成本考量

Dedicated RDS 實例的成本包括：
- 實例運行時間費用（依 instance class 計費）
- 儲存空間費用
- 備份儲存費用
- 資料傳輸費用（如果跨 AZ）

建議根據 tenant 的需求選擇適當的實例類型。

## 與 Shared Database 的比較

| 特性 | Shared DB | Dedicated DB |
|-----|-----------|--------------|
| 隔離性 | 資料庫層級 | 實例層級 |
| 效能 | 共享資源 | 獨立資源 |
| 成本 | 較低 | 較高 |
| 擴展性 | 受限於共享實例 | 可獨立擴展 |
| 適用場景 | 小型/標準 tenant | 大型/企業 tenant |

## 範例

詳細的使用範例請參考 `tenant-impl/example.tfvars` 中的 dedicated database 配置。

