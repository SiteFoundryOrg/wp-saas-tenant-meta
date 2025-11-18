resource "mysql_database" "tenant_database" {
  name = local.database_name
}