locals {
  tenant_id = "1afcbad5-69b4-4055-9e0b-9dffa156aa23"
  bucket_name = "wp-saas-tenant-terraform-state"
  tags = {
    Project     = "WordPress SaaS"
    Environment = "production"
    ManagedBy   = "Terraform"
    TenantId    = local.tenant_id
  }
}


# Configure the remote backend
remote_state {
  backend = "s3"

  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }

  config = {
    bucket = local.bucket_name
    key            = "${local.tenant_id}/${path_relative_to_include()}/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
  }
}

# Configure the AWS provider
generate "provider" {
  path = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents = <<EOF

    terraform {
      required_providers {
        aws = {
          source  = "hashicorp/aws"
          version = "~>6.0.0"
        }

        mysql = {
          source  = "petoju/mysql"
          version = "3.0.84"
        }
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

    provider "aws" {
      alias = "us"
      region = "us-east-1"
    }

    # default aws provider for tw
    provider "aws" {
      region = "ap-east-2"
    }

    provider "mysql" {
      endpoint = var.provider_config.mysql_endpoint
      username = var.provider_config.mysql_username
      password = var.provider_config.mysql_password
    }

    provider "kubernetes" {
      config_path = var.provider_config.kube_config_path
    }

    provider "helm" {
      kubernetes {
        config_path = var.provider_config.kube_config_path
      }
    }


EOF
}

# Configure the module
#
# The URL used here is a shorthand for
# "tfr://registry.terraform.io/terraform-aws-modules/vpc/aws?version=5.16.0".
#
# You can find the module at:
# https://registry.terraform.io/modules/terraform-aws-modules/vpc/aws/latest
#
# Note the extra `/` after the `tfr` protocol is required for the shorthand
# notation.
# Configure the inputs for the module
inputs = {
  # Tenant 基本配置
      bucket_name = local.bucket_name
      tenant_config = {
        tenant_id   = local.tenant_id
        environment = "production"
      }

      

      # Kubernetes 資源配置
      k8s_resources = {
        # Resource Quota
        cpu_request     = "1500m"
        cpu_limit       = "2000m"
        memory_request  = "2Gi"
        memory_limit    = "4Gi"
        storage_request = "15Gi"

        # 資源數量限制
        max_pods          = 10
        max_pvc_count     = 5
        max_services      = 5
        max_loadbalancers = 0
        max_nodeports     = 0
        max_configmaps    = 15
        max_secrets       = 15

        # Container 預設限制
        container_default_cpu_limit      = "250m"
        container_default_cpu_request    = "100m"
        container_default_memory_limit   = "256Mi"
        container_default_memory_request = "128Mi"

        # Container 最大/最小限制
        container_max_cpu    = "1000m"
        container_max_memory = "4Gi"
        container_min_cpu    = "10m"
        container_min_memory = "32Mi"

        # Pod 最大/最小限制
        pod_max_cpu    = "1000m"
        pod_max_memory = "2Gi"

        # PVC 限制
        pvc_max_storage = "20Gi"
        pvc_min_storage = "1Gi"

        # Network Policy
        enable_network_policy = true
        allow_ingress         = true

        # Security
        pod_security_standard = "privileged"
        automount_sa_token    = false

        # Priority Class
        create_priority_class = false
      }

      storage_config = {
        is_shared              = true
        db_user_password = "YourSecurePassword123!"
        dedicated_db_config = {
          vpc_name                = "wp-saas-vpc"
          instance_class          = "db.t3.small"
          allocated_storage       = 20
          max_allocated_storage   = 100
          engine_version          = "8.0.43"
          backup_retention_period = 7
        multi_az                = false
        skip_final_snapshot     = false
        deletion_protection     = true
        publicly_accessible     = false
        storage_encrypted       = true
        kms_key_id              = null  # 或指定 KMS key ARN
      }
      
    }

    network_config = {
      vpc_name = "wp-saas-vpc"
    }

    # Provider 配置
    provider_config = {
      mysql_endpoint   = "wp-saas-master-db.chmqkeqwg7a5.ap-east-2.rds.amazonaws.com:3306"
      mysql_username   = "admin"
      mysql_password   = "vjExGMJ6byMABypVlD1IwDX8ETSpcZCl"
      kube_config_path = "~/.kube/wp-saas"
    }


    routing_config = {
      domain = "wp.ainfolink.net"
      customers_domain = "site.devcloudhub.org"
    }


    github_config = {
      personal_access_token = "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"
    }

}