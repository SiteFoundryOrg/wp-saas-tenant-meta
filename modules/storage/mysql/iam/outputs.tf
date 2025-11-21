
output "database_user" {
  description = "The username for the database"
  value       = mysql_user.tenant_user.user
}

output "database_password" {
  description = "The password for the database user"
  value       = mysql_user.tenant_user.plaintext_password
  sensitive   = true
}

output "database_host" {
  description = "The host for the database user"
  value       = mysql_user.tenant_user.host
}

