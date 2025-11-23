resource "mysql_database" "tenant_database" {
  name = var.database_name
}

resource "mysql_user" "tenant_user" {
  user               = var.user_name
  plaintext_password = var.user_password
}

# Shared MySQL User
module "mysql-shared-user" {
  providers = {
    mysql = mysql
  }
  source        = "../iam"
  database_name = var.database_name
  user_password = var.user_password
  user          = var.user_name
}