output "database_name" {
  description = "The name of the created database"
  value       = mysql_database.tenant_database.name
}

output "database_endpoint" {
  description = "The endpoint of the database (host:port)"
  value       = mysql_user.tenant_user.host
}

output "database_address" {
  description = "The hostname of the database"
  value =  split(":", mysql_user.tenant_user.host)[0]
}