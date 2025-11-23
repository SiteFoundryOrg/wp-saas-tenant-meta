terraform {
  required_providers {
    mysql = {
      source                = "petoju/mysql"
      version               = "3.0.84"
      configuration_aliases = [mysql]
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

