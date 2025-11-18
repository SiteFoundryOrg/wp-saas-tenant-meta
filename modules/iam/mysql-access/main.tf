resource "mysql_user" "tenant_user" {
  user               = local.user_name
  host               = "%"
  plaintext_password = var.user_password
}

resource "mysql_grant" "tenant_user_grant" {
  user     = mysql_user.tenant_user.user
  host     = mysql_user.tenant_user.host
  database = var.database_name
  
  privileges = [
    "SELECT",
    "INSERT",
    "UPDATE",
    "DELETE",
    "CREATE",
    "DROP",
    "INDEX",
    "ALTER",
    "CREATE TEMPORARY TABLES",
    "LOCK TABLES",
    "EXECUTE",
    "CREATE VIEW",
    "SHOW VIEW",
    "CREATE ROUTINE",
    "ALTER ROUTINE",
    "TRIGGER"
  ]
}
