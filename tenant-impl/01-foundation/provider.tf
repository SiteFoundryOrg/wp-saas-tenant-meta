terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }

    mysql = {
      source  = "petoju/mysql"
      version = "3.0.84"
    }
  }

  backend "s3" {
    # Note: key must be set via -backend-config or backend.hcl
    # Example: terraform init -backend-config="key=YOUR_TENANT_ID/foundation/terraform.tfstate"
    region = "us-east-1"
    bucket = "wp-saas-tenant-terraform-state"
  }
}

provider "aws" {
  alias = "us"
  region = "us-east-1"
}

provider "aws" {
  alias = "tw"
  region = "ap-east-2"
}

provider "mysql" {
  endpoint = var.provider_config.mysql_endpoint
  username = var.provider_config.mysql_username
  password = var.provider_config.mysql_password
}

