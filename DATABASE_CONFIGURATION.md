# 資料庫配置指南

本專案支援兩種 MySQL 資料庫配置模式：**Shared Database** 和 **Dedicated Database**。

## 📊 配置模式比較

| 特性 | Shared Database | Dedicated Database |
|-----|----------------|-------------------|
| **隔離層級** | 資料庫層級（同一 MySQL 實例） | 實例層級（獨立 RDS） |
| **資源分配** | 共享 CPU、記憶體、IOPS | 獨立 CPU、記憶體、IOPS |
| **效能** | 受其他 tenant 影響 | 完全獨立，不受影響 |
| **成本** | 💰 低（共享成本） | 💰💰💰 高（獨立實例） |
| **擴展性** | 受限於共享實例容量 | 可獨立垂直/水平擴展 |
| **備份** | 統一備份策略 | 可自訂備份策略 |
| **維護** | 統一維護窗口 | 可自訂維護窗口 |
| **安全性** | 邏輯隔離 | 物理隔離 |
| **適用場景** | 小型、標準 tenant | 大型、企業級 tenant |

## 🔧 配置方式

### 1. Shared Database 配置

適用於大多數標準 tenant，在共享的 MySQL 實例上創建獨立的資料庫。

#### 配置範例

```hcl
storage_config = {
  bucket_name         = "wp-saas-stg-tenant-media-store"
  db_type             = "shared"
  mysql_user_password = "test-password123"
  dedicated_db_config = null
}
```

#### 特點
- ✅ 成本效益高
- ✅ 快速部署
- ✅ 適合大量小型 tenant
- ⚠️ 資源共享可能影響效能
- ⚠️ 無法獨立調整資源

#### 輸出值
```hcl
# Shared DB 專用輸出
mysql_shared_database_name     = "wp_2afccad5_69b3_405a_9e0a_9dffa156aa2c"
mysql_shared_database_user     = "wp_user_2afccad5"
mysql_shared_database_password = "(sensitive)"

# 統一輸出（自動對應到 shared）
database_name     = "wp_2afccad5_69b3_405a_9e0a_9dffa156aa2c"
database_host     = "localhost:3306"
database_username = "wp_user_2afccad5"
database_password = "(sensitive)"
```

### 2. Dedicated Database 配置

適用於大型或企業級 tenant，創建獨立的 AWS RDS MySQL 實例。

#### 配置範例

```hcl
storage_config = {
  bucket_name         = "wp-saas-stg-tenant-media-store"
  db_type             = "dedicated"
  mysql_user_password = null
  dedicated_db_config = {
    instance_class          = "db.t3.small"
    allocated_storage       = 20
    max_allocated_storage   = 100
    engine_version          = "8.0.35"
    master_username         = "admin"
    master_password         = "YourSecurePassword123!"
    backup_retention_period = 7
    multi_az                = false
    vpc_security_group_ids  = ["sg-0123456789abcdef0"]
    db_subnet_group_name    = "wp-saas-db-subnet-group"
    skip_final_snapshot     = false
    deletion_protection     = true
    publicly_accessible     = false
    storage_encrypted       = true
    kms_key_id              = null
    tags = {
      Project     = "WordPress SaaS"
      Environment = "production"
    }
  }
}
```

#### 特點
- ✅ 完全隔離的資源
- ✅ 可獨立擴展
- ✅ 自訂備份和維護策略
- ✅ 更高的安全性和合規性
- ⚠️ 成本較高
- ⚠️ 部署時間較長

#### 輸出值
```hcl
# Dedicated DB 專用輸出
mysql_dedicated_database_name     = "wp_2afccad5_69b3_405a_9e0a_9dffa156aa2c"
mysql_dedicated_endpoint          = "wp-tenant-xxx.xxxxx.us-east-1.rds.amazonaws.com:3306"
mysql_dedicated_address           = "wp-tenant-xxx.xxxxx.us-east-1.rds.amazonaws.com"
mysql_dedicated_port              = 3306
mysql_dedicated_master_username   = "admin"
mysql_dedicated_master_password   = "(sensitive)"
mysql_dedicated_arn               = "arn:aws:rds:us-east-1:..."
mysql_dedicated_resource_id       = "db-XXX"

# 統一輸出（自動對應到 dedicated）
database_name     = "wp_2afccad5_69b3_405a_9e0a_9dffa156aa2c"
database_host     = "wp-tenant-xxx.xxxxx.us-east-1.rds.amazonaws.com"
database_username = "admin"
database_password = "(sensitive)"
```

## 🎯 選擇建議

### 使用 Shared Database 的情況

- 🏢 **小型企業或個人用戶**
- 📊 **預期流量 < 10,000 請求/天**
- 💾 **資料量 < 5GB**
- 💰 **成本敏感**
- ⚡ **需要快速部署**

### 使用 Dedicated Database 的情況

- 🏢 **企業級客戶**
- 📊 **預期流量 > 50,000 請求/天**
- 💾 **資料量 > 20GB**
- 🔒 **有嚴格的合規要求**
- 📈 **需要可預測的效能**
- 🎛️ **需要自訂資料庫配置**

## 🔄 遷移策略

### 從 Shared 遷移到 Dedicated

1. **創建 Dedicated RDS 實例**
   ```bash
   # 更新 tfvars 配置為 dedicated
   terraform plan
   terraform apply
   ```

2. **資料遷移**
   ```bash
   # 使用 mysqldump 匯出
   mysqldump -h shared-host -u user -p database_name > backup.sql
   
   # 匯入到 dedicated instance
   mysql -h dedicated-host -u admin -p database_name < backup.sql
   ```

3. **更新應用配置**
   - 更新連線字串指向新的 RDS endpoint
   - 測試應用連線

4. **清理舊資料**
   ```bash
   # 確認遷移成功後，刪除 shared database
   ```

### 從 Dedicated 降級到 Shared

類似的流程，但方向相反。注意：降級前請確保 shared 實例有足夠容量。

## 📝 最佳實踐

### Shared Database

1. **監控資源使用**：定期檢查共享實例的 CPU、記憶體、連線數
2. **設定連線池**：限制每個 tenant 的最大連線數
3. **資料庫大小限制**：為每個 tenant 設定儲存配額
4. **定期清理**：清理過期的資料和日誌

### Dedicated Database

1. **右側實例大小**：根據實際負載選擇合適的 instance class
2. **啟用自動擴展**：設定 `max_allocated_storage` 避免空間不足
3. **Multi-AZ 部署**：生產環境建議啟用 `multi_az = true`
4. **加密**：啟用 `storage_encrypted = true`
5. **備份策略**：設定適當的 `backup_retention_period`
6. **監控告警**：設定 CloudWatch 告警監控關鍵指標
7. **定期快照**：除了自動備份，定期創建手動快照

## 🔐 安全性建議

### 密碼管理

```hcl
# 不建議：硬編碼密碼
master_password = "MyPassword123"

# 建議：使用 AWS Secrets Manager
data "aws_secretsmanager_secret_version" "db_password" {
  secret_id = "wp-saas/tenant/${var.tenant_id}/db-password"
}

master_password = data.aws_secretsmanager_secret_version.db_password.secret_string
```

### 網路安全

```hcl
# Dedicated DB 應放在私有子網路
publicly_accessible = false

# 限制安全群組規則
vpc_security_group_ids = ["sg-private-db-access"]
```

## 💰 成本估算

### Shared Database
- **每個 tenant**: ~$0.50 - $2/月
- **主要成本**: 共享實例費用 ÷ tenant 數量

### Dedicated Database (以 db.t3.small 為例)
- **實例費用**: ~$30/月
- **儲存費用**: ~$2.30/月 (20GB gp3)
- **備份費用**: ~$0.50/月 (假設 10GB 備份)
- **總計**: ~$33/月

## 📚 相關文件

- [Dedicated MySQL Module README](./modules/storage/mysql/dedicated/README.md)
- [Terraform Architecture](./TERRAFORM_ARCHITECTURE.md)
- [Example Configuration](./tenant-impl/example.tfvars)

## ❓ 常見問題

### Q: 可以在運行時切換資料庫類型嗎？
A: 可以，但需要進行資料遷移。建議在維護窗口進行。

### Q: Dedicated DB 可以降級實例大小嗎？
A: 可以，修改 `db_instance_class` 並執行 `terraform apply`。會有短暫的停機時間。

### Q: 如何監控 Shared DB 的資源使用？
A: 使用 MySQL 的 `INFORMATION_SCHEMA` 查詢每個資料庫的大小和連線數。

### Q: Dedicated DB 的備份存放在哪裡？
A: AWS RDS 自動備份存放在 S3，由 AWS 管理，不會顯示在您的 S3 bucket 中。

### Q: 如何測試資料庫連線？
A: 使用 `terraform output` 獲取連線資訊，然後使用 MySQL 客戶端測試連線。

