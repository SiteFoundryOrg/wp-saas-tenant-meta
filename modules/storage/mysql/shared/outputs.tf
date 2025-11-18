output "database_name" {
  description = "The name of the created database"
  value       = mysql_database.tenant_database.name
}