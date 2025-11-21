resource "mysql_database" "tenant_database" {
  name = local.database_name
}

resource "mysql_user" "tenant_user" {
  name = local.user_name
  password = var.user_password
}