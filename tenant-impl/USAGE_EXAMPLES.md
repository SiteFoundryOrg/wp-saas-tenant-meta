# Tenant Implementation Usage Examples

本文檔提供不同場景下的配置範例。

## 📋 目錄

1. [基本 Shared Database 配置](#1-基本-shared-database-配置)
2. [生產環境 Dedicated Database 配置](#2-生產環境-dedicated-database-配置)
3. [開發環境配置](#3-開發環境配置)
4. [高可用性配置](#4-高可用性配置)
5. [成本優化配置](#5-成本優化配置)
6. [企業級配置](#6-企業級配置)

---

## 1. 基本 Shared Database 配置

**適用場景**: 小型 tenant、開發/測試環境、成本敏感

### example-shared-basic.tfvars

```hcl
# Tenant 基本配置
tenant_config = {
  tenant_id   = "basic-tenant-001"
  environment = "production"
}

# Kubernetes 資源配置（基本配置）
k8s_resources = {
  cpu_request     = "500m"
  cpu_limit       = "1000m"
  memory_request  = "512Mi"
  memory_limit    = "2Gi"
  storage_request = "10Gi"

  max_pods          = 5
  max_pvc_count     = 0
  max_services      = 3
  max_loadbalancers = 0
  max_nodeports     = 0
  max_configmaps    = 10
  max_secrets       = 10

  container_default_cpu_limit      = "200m"
  container_default_cpu_request    = "100m"
  container_default_memory_limit   = "256Mi"
  container_default_memory_request = "128Mi"

  container_max_cpu    = "500m"
  container_max_memory = "1Gi"
  container_min_cpu    = "10m"
  container_min_memory = "32Mi"

  pod_max_cpu    = "500m"
  pod_max_memory = "1Gi"

  pvc_max_storage = "15Gi"
  pvc_min_storage = "1Gi"

  enable_network_policy = true
  allow_ingress         = true
  pod_security_standard = "baseline"
  automount_sa_token    = false
  create_priority_class = false
}

# 儲存配置 - Shared Database
storage_config = {
  bucket_name         = "wp-saas-prod-tenant-media"
  db_type             = "shared"
  mysql_user_password = "ChangeMe123!"  # 建議使用 Secrets Manager
  dedicated_db_config = null
}

# Provider 配置
provider_config = {
  aws_region       = "us-east-1"
  mysql_endpoint   = "shared-mysql.internal:3306"
  mysql_username   = "root"
  mysql_password   = "RootPassword123!"
  kube_config_path = "~/.kube/config"
}

# Backend 配置
backend_config = {
  s3_region = "us-east-1"
  s3_bucket = "wp-saas-terraform-state"
}
```

---

## 2. 生產環境 Dedicated Database 配置

**適用場景**: 中大型 tenant、生產環境、需要獨立資源

### example-dedicated-production.tfvars

```hcl
# Tenant 基本配置
tenant_config = {
  tenant_id   = "enterprise-client-001"
  environment = "production"
}

# Kubernetes 資源配置（生產級）
k8s_resources = {
  cpu_request     = "2000m"
  cpu_limit       = "4000m"
  memory_request  = "4Gi"
  memory_limit    = "8Gi"
  storage_request = "50Gi"

  max_pods          = 20
  max_pvc_count     = 5
  max_services      = 10
  max_loadbalancers = 2
  max_nodeports     = 0
  max_configmaps    = 30
  max_secrets       = 30

  container_default_cpu_limit      = "500m"
  container_default_cpu_request    = "250m"
  container_default_memory_limit   = "512Mi"
  container_default_memory_request = "256Mi"

  container_max_cpu    = "2000m"
  container_max_memory = "4Gi"
  container_min_cpu    = "50m"
  container_min_memory = "64Mi"

  pod_max_cpu    = "2000m"
  pod_max_memory = "4Gi"

  pvc_max_storage = "100Gi"
  pvc_min_storage = "5Gi"

  enable_network_policy = true
  allow_ingress         = true
  pod_security_standard = "restricted"
  automount_sa_token    = false
  create_priority_class = true
}

# 儲存配置 - Dedicated Database
storage_config = {
  bucket_name         = "wp-saas-prod-enterprise-media"
  db_type             = "dedicated"
  mysql_user_password = null
  dedicated_db_config = {
    instance_class          = "db.t3.medium"
    allocated_storage       = 100
    max_allocated_storage   = 500
    engine_version          = "8.0.35"
    master_username         = "admin"
    master_password         = "VerySecurePassword123!@#"
    backup_retention_period = 14
    multi_az                = false  # 成本考量，可改為 true
    vpc_security_group_ids  = ["sg-0a1b2c3d4e5f6g7h8"]
    db_subnet_group_name    = "wp-saas-prod-db-subnet"
    skip_final_snapshot     = false
    deletion_protection     = true
    publicly_accessible     = false
    storage_encrypted       = true
    kms_key_id              = "arn:aws:kms:us-east-1:123456789012:key/12345678-1234-1234-1234-123456789012"
    tags = {
      Project     = "WordPress SaaS"
      Environment = "production"
      Client      = "Enterprise Client 001"
      CostCenter  = "CC-12345"
    }
  }
}

# Provider 配置
provider_config = {
  aws_region       = "us-east-1"
  mysql_endpoint   = "not-used-for-dedicated"
  mysql_username   = "not-used-for-dedicated"
  mysql_password   = "not-used-for-dedicated"
  kube_config_path = "~/.kube/prod-cluster"
}

# Backend 配置
backend_config = {
  s3_region = "us-east-1"
  s3_bucket = "wp-saas-prod-terraform-state"
}
```

---

## 3. 開發環境配置

**適用場景**: 開發、測試、staging 環境

### example-dev-environment.tfvars

```hcl
# Tenant 基本配置
tenant_config = {
  tenant_id   = "dev-tenant-001"
  environment = "development"
}

# Kubernetes 資源配置（開發環境）
k8s_resources = {
  cpu_request     = "250m"
  cpu_limit       = "500m"
  memory_request  = "256Mi"
  memory_limit    = "1Gi"
  storage_request = "5Gi"

  max_pods          = 3
  max_pvc_count     = 0
  max_services      = 2
  max_loadbalancers = 0
  max_nodeports     = 0
  max_configmaps    = 5
  max_secrets       = 5

  container_default_cpu_limit      = "100m"
  container_default_cpu_request    = "50m"
  container_default_memory_limit   = "128Mi"
  container_default_memory_request = "64Mi"

  container_max_cpu    = "250m"
  container_max_memory = "512Mi"
  container_min_cpu    = "10m"
  container_min_memory = "32Mi"

  pod_max_cpu    = "250m"
  pod_max_memory = "512Mi"

  pvc_max_storage = "10Gi"
  pvc_min_storage = "1Gi"

  enable_network_policy = false  # 開發環境可關閉
  allow_ingress         = true
  pod_security_standard = "baseline"
  automount_sa_token    = false
  create_priority_class = false
}

# 儲存配置 - Shared Database（開發環境使用 shared）
storage_config = {
  bucket_name         = "wp-saas-dev-tenant-media"
  db_type             = "shared"
  mysql_user_password = "dev-password-123"
  dedicated_db_config = null
}

# Provider 配置
provider_config = {
  aws_region       = "us-east-1"
  mysql_endpoint   = "dev-mysql.internal:3306"
  mysql_username   = "root"
  mysql_password   = "dev-root-pass"
  kube_config_path = "~/.kube/dev-cluster"
}

# Backend 配置
backend_config = {
  s3_region = "us-east-1"
  s3_bucket = "wp-saas-dev-terraform-state"
}
```

---

## 4. 高可用性配置

**適用場景**: 關鍵業務、需要高可用性、零停機要求

### example-high-availability.tfvars

```hcl
# Tenant 基本配置
tenant_config = {
  tenant_id   = "critical-service-001"
  environment = "production"
}

# Kubernetes 資源配置（高可用）
k8s_resources = {
  cpu_request     = "4000m"
  cpu_limit       = "8000m"
  memory_request  = "8Gi"
  memory_limit    = "16Gi"
  storage_request = "100Gi"

  max_pods          = 50
  max_pvc_count     = 10
  max_services      = 20
  max_loadbalancers = 3
  max_nodeports     = 0
  max_configmaps    = 50
  max_secrets       = 50

  container_default_cpu_limit      = "1000m"
  container_default_cpu_request    = "500m"
  container_default_memory_limit   = "1Gi"
  container_default_memory_request = "512Mi"

  container_max_cpu    = "4000m"
  container_max_memory = "8Gi"
  container_min_cpu    = "100m"
  container_min_memory = "128Mi"

  pod_max_cpu    = "4000m"
  pod_max_memory = "8Gi"

  pvc_max_storage = "500Gi"
  pvc_min_storage = "10Gi"

  enable_network_policy = true
  allow_ingress         = true
  pod_security_standard = "restricted"
  automount_sa_token    = false
  create_priority_class = true
}

# 儲存配置 - Dedicated Database with Multi-AZ
storage_config = {
  bucket_name         = "wp-saas-ha-tenant-media"
  db_type             = "dedicated"
  mysql_user_password = null
  dedicated_db_config = {
    instance_class          = "db.r6g.xlarge"  # 記憶體優化型
    allocated_storage       = 200
    max_allocated_storage   = 1000
    engine_version          = "8.0.35"
    master_username         = "admin"
    master_password         = "UltraSecurePassword123!@#$"
    backup_retention_period = 30  # 保留 30 天
    multi_az                = true  # 啟用 Multi-AZ
    vpc_security_group_ids  = ["sg-ha-db-primary", "sg-ha-db-backup"]
    db_subnet_group_name    = "wp-saas-ha-db-subnet"
    skip_final_snapshot     = false
    deletion_protection     = true
    publicly_accessible     = false
    storage_encrypted       = true
    kms_key_id              = "arn:aws:kms:us-east-1:123456789012:key/ha-encryption-key"
    tags = {
      Project         = "WordPress SaaS"
      Environment     = "production"
      Tier            = "critical"
      HighAvailability = "true"
      BackupPolicy    = "30-days"
    }
  }
}

# Provider 配置
provider_config = {
  aws_region       = "us-east-1"
  mysql_endpoint   = "not-used-for-dedicated"
  mysql_username   = "not-used-for-dedicated"
  mysql_password   = "not-used-for-dedicated"
  kube_config_path = "~/.kube/prod-ha-cluster"
}

# Backend 配置
backend_config = {
  s3_region = "us-east-1"
  s3_bucket = "wp-saas-ha-terraform-state"
}
```

---

## 5. 成本優化配置

**適用場景**: 預算有限、非關鍵業務、可接受較低效能

### example-cost-optimized.tfvars

```hcl
# Tenant 基本配置
tenant_config = {
  tenant_id   = "budget-tenant-001"
  environment = "production"
}

# Kubernetes 資源配置（最小化）
k8s_resources = {
  cpu_request     = "100m"
  cpu_limit       = "250m"
  memory_request  = "128Mi"
  memory_limit    = "512Mi"
  storage_request = "2Gi"

  max_pods          = 2
  max_pvc_count     = 0
  max_services      = 1
  max_loadbalancers = 0
  max_nodeports     = 0
  max_configmaps    = 5
  max_secrets       = 5

  container_default_cpu_limit      = "50m"
  container_default_cpu_request    = "25m"
  container_default_memory_limit   = "128Mi"
  container_default_memory_request = "64Mi"

  container_max_cpu    = "100m"
  container_max_memory = "256Mi"
  container_min_cpu    = "10m"
  container_min_memory = "32Mi"

  pod_max_cpu    = "100m"
  pod_max_memory = "256Mi"

  pvc_max_storage = "5Gi"
  pvc_min_storage = "1Gi"

  enable_network_policy = false
  allow_ingress         = true
  pod_security_standard = "baseline"
  automount_sa_token    = false
  create_priority_class = false
}

# 儲存配置 - Shared Database（最經濟）
storage_config = {
  bucket_name         = "wp-saas-budget-tenant-media"
  db_type             = "shared"
  mysql_user_password = "budget-pass-123"
  dedicated_db_config = null
}

# Provider 配置
provider_config = {
  aws_region       = "us-east-1"
  mysql_endpoint   = "shared-mysql.internal:3306"
  mysql_username   = "root"
  mysql_password   = "shared-root-pass"
  kube_config_path = "~/.kube/config"
}

# Backend 配置
backend_config = {
  s3_region = "us-east-1"
  s3_bucket = "wp-saas-terraform-state"
}
```

---

## 6. 企業級配置

**適用場景**: 大型企業客戶、嚴格合規要求、高效能需求

### example-enterprise.tfvars

```hcl
# Tenant 基本配置
tenant_config = {
  tenant_id   = "acme-corp-prod"
  environment = "production"
}

# Kubernetes 資源配置（企業級）
k8s_resources = {
  cpu_request     = "8000m"
  cpu_limit       = "16000m"
  memory_request  = "16Gi"
  memory_limit    = "32Gi"
  storage_request = "200Gi"

  max_pods          = 100
  max_pvc_count     = 20
  max_services      = 50
  max_loadbalancers = 5
  max_nodeports     = 0
  max_configmaps    = 100
  max_secrets       = 100

  container_default_cpu_limit      = "2000m"
  container_default_cpu_request    = "1000m"
  container_default_memory_limit   = "2Gi"
  container_default_memory_request = "1Gi"

  container_max_cpu    = "8000m"
  container_max_memory = "16Gi"
  container_min_cpu    = "100m"
  container_min_memory = "256Mi"

  pod_max_cpu    = "8000m"
  pod_max_memory = "16Gi"

  pvc_max_storage = "1Ti"
  pvc_min_storage = "10Gi"

  enable_network_policy = true
  allow_ingress         = true
  pod_security_standard = "restricted"
  automount_sa_token    = false
  create_priority_class = true
}

# 儲存配置 - Dedicated Database（企業級）
storage_config = {
  bucket_name         = "acme-corp-prod-media"
  db_type             = "dedicated"
  mysql_user_password = null
  dedicated_db_config = {
    instance_class          = "db.r6g.2xlarge"  # 高效能實例
    allocated_storage       = 500
    max_allocated_storage   = 2000
    engine_version          = "8.0.35"
    master_username         = "acme_admin"
    master_password         = "Enterprise!Secure@Password#2024$"
    backup_retention_period = 35  # 最大保留期
    multi_az                = true
    vpc_security_group_ids  = ["sg-enterprise-db-primary", "sg-enterprise-db-backup", "sg-enterprise-monitoring"]
    db_subnet_group_name    = "acme-corp-db-subnet-group"
    skip_final_snapshot     = false
    deletion_protection     = true
    publicly_accessible     = false
    storage_encrypted       = true
    kms_key_id              = "arn:aws:kms:us-east-1:123456789012:key/enterprise-master-key"
    tags = {
      Project          = "WordPress SaaS"
      Environment      = "production"
      Client           = "ACME Corporation"
      Tier             = "enterprise"
      Compliance       = "SOC2,HIPAA,PCI-DSS"
      CostCenter       = "CC-ENTERPRISE-001"
      DataClassification = "confidential"
      BackupPolicy     = "35-days"
      DisasterRecovery = "enabled"
    }
  }
}

# Provider 配置
provider_config = {
  aws_region       = "us-east-1"
  mysql_endpoint   = "not-used-for-dedicated"
  mysql_username   = "not-used-for-dedicated"
  mysql_password   = "not-used-for-dedicated"
  kube_config_path = "~/.kube/enterprise-cluster"
}

# Backend 配置
backend_config = {
  s3_region = "us-east-1"
  s3_bucket = "acme-corp-terraform-state"
}
```

---

## 🚀 使用方法

### 1. 選擇適合的範例

根據您的需求選擇上述範例之一。

### 2. 複製並修改

```bash
# 複製範例
cp example-shared-basic.tfvars my-tenant.tfvars

# 編輯配置
vim my-tenant.tfvars
```

### 3. 初始化 Terraform

```bash
cd tenant-impl
terraform init
```

### 4. 規劃變更

```bash
terraform plan -var-file=my-tenant.tfvars
```

### 5. 應用配置

```bash
terraform apply -var-file=my-tenant.tfvars
```

### 6. 查看輸出

```bash
terraform output
```

---

## 📊 配置對照表

| 場景 | DB Type | Instance Class | Storage | Multi-AZ | 月成本估算 |
|-----|---------|---------------|---------|----------|-----------|
| 基本 Shared | shared | N/A | N/A | N/A | ~$2 |
| 生產 Dedicated | dedicated | db.t3.medium | 100GB | No | ~$70 |
| 開發環境 | shared | N/A | N/A | N/A | ~$1 |
| 高可用性 | dedicated | db.r6g.xlarge | 200GB | Yes | ~$500 |
| 成本優化 | shared | N/A | N/A | N/A | ~$1 |
| 企業級 | dedicated | db.r6g.2xlarge | 500GB | Yes | ~$1200 |

---

## 🔐 安全性最佳實踐

### 密碼管理

**不建議**:
```hcl
mysql_user_password = "hardcoded-password"
```

**建議**:
```hcl
# 使用環境變數
export TF_VAR_mysql_password=$(aws secretsmanager get-secret-value --secret-id my-secret --query SecretString --output text)

# 或使用 data source
data "aws_secretsmanager_secret_version" "db_password" {
  secret_id = "wp-saas/tenant/${var.tenant_id}/db-password"
}
```

### 狀態檔案加密

```hcl
backend_config = {
  s3_region         = "us-east-1"
  s3_bucket         = "wp-saas-terraform-state"
  encrypt           = true
  kms_key_id        = "arn:aws:kms:us-east-1:123456789012:key/state-encryption-key"
  dynamodb_table    = "terraform-state-lock"
}
```

---

## 📝 相關文件

- [Database Configuration Guide](../DATABASE_CONFIGURATION.md)
- [Shared vs Dedicated Comparison](../modules/storage/mysql/COMPARISON.md)
- [Dedicated MySQL Module README](../modules/storage/mysql/dedicated/README.md)

