terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.23"
    }

    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }

    mysql = {
      source  = "petoju/mysql"
      version = "3.0.84"
    }

    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.1.1"
    }
  }

  backend "s3" {
    region = "us-east-1"
    bucket = "wp-saas-stg-tenant-terraform-state"
    key = "2afccad5-69b3-405a-9e0a-9dffa156aa2c/terraform.tfstate"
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


provider "kubernetes" {
  config_path = var.provider_config.kube_config_path
}

provider "helm" {
  kubernetes {
    config_path = var.provider_config.kube_config_path
  }
}