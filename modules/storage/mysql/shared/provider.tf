terraform {
  required_providers {
    mysql = {
      source  = "petoju/mysql"
      version = "3.0.84"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}