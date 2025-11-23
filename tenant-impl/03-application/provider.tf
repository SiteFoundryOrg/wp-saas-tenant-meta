terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.23"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.11"
    }
  }

  backend "s3" {
    # Note: key must be set via -backend-config or backend.hcl
    # Example: terraform init -backend-config="key=YOUR_TENANT_ID/application/terraform.tfstate"
    region = "us-east-1"
    bucket = "wp-saas-tenant-terraform-state"
  }
}

provider "kubernetes" {
  config_path = var.provider_config.kube_config_path
}

provider "helm" {
  kubernetes {
    config_path = var.provider_config.kube_config_path
  }
}

