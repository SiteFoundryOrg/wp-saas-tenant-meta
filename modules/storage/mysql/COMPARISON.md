# MySQL Storage Comparison: Shared vs Dedicated

## 快速比較表

| 項目 | Shared Database | Dedicated Database |
|-----|----------------|-------------------|
| **Module Path** | `modules/storage/mysql/shared` | `modules/storage/mysql/dedicated` |
| **資源類型** | MySQL Database | AWS RDS Instance |
| **Provider** | MySQL Provider | AWS Provider |
| **隔離級別** | Database Level | Instance Level |

## 輸入參數比較

### Shared Database

```hcl
module "mysql-shared-db" {
  source    = "../modules/storage/mysql/shared"
  tenant_id = "xxx-xxx-xxx"
}
```

**必填參數**:
- `tenant_id` (string)

**總參數數**: 1

### Dedicated Database

```hcl
module "mysql-dedicated-db" {
  source = "../modules/storage/mysql/dedicated"
  
  # 必填
  tenant_id       = "xxx-xxx-xxx"
  master_password = "SecurePassword123!"
  
  # 可選（有預設值）
  db_instance_class       = "db.t3.micro"
  allocated_storage       = 20
  max_allocated_storage   = 100
  engine_version          = "8.0"
  master_username         = "admin"
  backup_retention_period = 7
  multi_az                = false
  # ... 更多參數
}
```

**必填參數**:
- `tenant_id` (string)
- `master_password` (string, sensitive)

**總參數數**: 17 (15 個可選)

## 輸出值比較

### Shared Database

```hcl
output "database_name" {
  value = "wp_2afccad5_69b3_405a_9e0a_9dffa156aa2c"
}
```

**輸出數量**: 1
- `database_name`

### Dedicated Database

```hcl
output "database_name" {
  value = "wp_2afccad5_69b3_405a_9e0a_9dffa156aa2c"
}

output "database_endpoint" {
  value = "wp-tenant-xxx.xxxxx.us-east-1.rds.amazonaws.com:3306"
}

output "database_address" {
  value = "wp-tenant-xxx.xxxxx.us-east-1.rds.amazonaws.com"
}

output "database_port" {
  value = 3306
}

# ... 更多輸出
```

**輸出數量**: 11
- `database_name`
- `database_endpoint`
- `database_address`
- `database_port`
- `database_arn`
- `database_id`
- `database_resource_id`
- `master_username` (sensitive)
- `master_password` (sensitive)
- `parameter_group_name`
- `parameter_group_arn`

## 資源創建比較

### Shared Database

**創建的資源**:
1. `mysql_database.tenant_database` - MySQL 資料庫

**創建時間**: ~5 秒

### Dedicated Database

**創建的資源**:
1. `aws_db_instance.tenant_database` - RDS 實例
2. `aws_db_parameter_group.tenant_params` - 參數群組

**創建時間**: ~10-15 分鐘

## 命名規則比較

### Database Name (兩者相同)
```
wp_{tenant_id with dashes replaced by underscores}
```
範例: `wp_2afccad5_69b3_405a_9e0a_9dffa156aa2c`

### Identifier (僅 Dedicated)
```
wp-tenant-{tenant_id}
```
範例: `wp-tenant-2afccad5-69b3-405a-9e0a-9dffa156aa2c`

## 成本比較

### Shared Database
- **固定成本**: 共享 MySQL 實例費用
- **變動成本**: 幾乎為零（僅儲存空間）
- **每個 Tenant**: ~$0.50 - $2/月

### Dedicated Database
- **固定成本**: RDS 實例費用（24/7 運行）
- **變動成本**: 儲存、備份、資料傳輸
- **每個 Tenant**: ~$30 - $500+/月（取決於實例大小）

## 效能特性比較

| 特性 | Shared | Dedicated |
|-----|--------|-----------|
| **CPU** | 共享 | 獨立 |
| **Memory** | 共享 | 獨立 |
| **IOPS** | 共享 | 獨立（可配置） |
| **Connections** | 共享池 | 獨立池 |
| **Query Performance** | 受其他 tenant 影響 | 不受影響 |

## 可擴展性比較

### Shared Database
- ❌ 無法垂直擴展單一 tenant
- ❌ 受限於共享實例容量
- ✅ 水平擴展：增加更多共享實例

### Dedicated Database
- ✅ 可垂直擴展（更改 instance class）
- ✅ 儲存空間自動擴展
- ✅ 可啟用 Read Replicas
- ✅ 完全獨立擴展

## 維護和管理比較

### Shared Database
- **備份**: 統一備份策略
- **升級**: 影響所有 tenant
- **維護窗口**: 統一維護窗口
- **監控**: 需要額外邏輯區分 tenant

### Dedicated Database
- **備份**: 獨立備份策略（可自訂）
- **升級**: 僅影響單一 tenant
- **維護窗口**: 可自訂維護窗口
- **監控**: AWS CloudWatch 原生支援

## 安全性比較

### Shared Database
- **隔離**: 邏輯隔離（資料庫層級）
- **權限**: MySQL 用戶權限
- **加密**: 取決於共享實例設定
- **審計**: 需要額外配置

### Dedicated Database
- **隔離**: 物理隔離（實例層級）
- **權限**: IAM + MySQL 雙重控制
- **加密**: 可獨立配置（傳輸 + 靜態）
- **審計**: AWS CloudTrail + RDS 日誌

## 災難恢復比較

### Shared Database
- **RPO**: 取決於共享實例備份頻率
- **RTO**: 較長（需要從共享備份中恢復）
- **Point-in-Time Recovery**: 有限

### Dedicated Database
- **RPO**: 可低至 5 分鐘
- **RTO**: 較短（獨立恢復）
- **Point-in-Time Recovery**: 完整支援
- **Cross-Region Backup**: 支援

## 合規性考量

### Shared Database
- ⚠️ 可能不符合某些合規要求
- ⚠️ 資料共處一個實例
- ✅ 適合一般用途

### Dedicated Database
- ✅ 符合大多數合規要求
- ✅ 完全隔離
- ✅ 適合 HIPAA, PCI-DSS, SOC 2 等

## 使用建議

### 選擇 Shared Database 當:
- 💰 成本是主要考量
- 📊 流量和資料量小
- ⚡ 需要快速部署
- 👥 管理大量小型 tenant

### 選擇 Dedicated Database 當:
- 🏢 企業級客戶
- 📈 需要可預測的效能
- 🔒 有嚴格的合規要求
- 💾 資料量大或成長快速
- 🎛️ 需要自訂資料庫配置

## 遷移路徑

### Shared → Dedicated
```
1. 創建 Dedicated RDS
2. mysqldump 匯出資料
3. 匯入到 Dedicated RDS
4. 更新應用配置
5. 測試驗證
6. 切換流量
7. 刪除 Shared DB
```

**停機時間**: 5-30 分鐘（取決於資料量）

### Dedicated → Shared
```
1. 確認 Shared 實例容量
2. mysqldump 匯出資料
3. 創建 Shared DB
4. 匯入資料
5. 更新應用配置
6. 測試驗證
7. 切換流量
8. 刪除 Dedicated RDS
```

**停機時間**: 5-30 分鐘（取決於資料量）

## 監控指標建議

### Shared Database
- 每個資料庫的大小
- 每個資料庫的連線數
- 查詢執行時間（按資料庫）
- 共享實例的整體負載

### Dedicated Database
- CPU 使用率
- 記憶體使用率
- IOPS
- 連線數
- 複製延遲（如果使用 Read Replica）
- 儲存空間使用率
- 備份狀態

## 總結

| 考量因素 | 推薦方案 |
|---------|---------|
| 成本敏感 | Shared |
| 效能要求高 | Dedicated |
| 大量小型 tenant | Shared |
| 少量大型 tenant | Dedicated |
| 快速部署 | Shared |
| 合規要求嚴格 | Dedicated |
| 需要自訂配置 | Dedicated |
| 簡單管理 | Shared |

