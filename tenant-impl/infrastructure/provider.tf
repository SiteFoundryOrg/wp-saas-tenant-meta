terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.23"
    }
  }

  backend "s3" {
    # Note: key must be set via -backend-config or backend.hcl
    # Example: terraform init -backend-config="key=YOUR_TENANT_ID/infrastructure/terraform.tfstate"
    region = "us-east-1"
    bucket = "wp-saas-tenant-terraform-state"
  }
}

provider "kubernetes" {
  config_path = var.provider_config.kube_config_path
}

