output "database_name" {
  description = "The name of the created database"
  value       = mysql_database.tenant_database.name
}

output "database_endpoint" {
  description = "The endpoint of the database (host:port)"
    value       = var.mysql_endpoint
  }

output "database_address" {
  description = "The hostname of the database"
  value =  split(":", var.mysql_endpoint)[0]
}