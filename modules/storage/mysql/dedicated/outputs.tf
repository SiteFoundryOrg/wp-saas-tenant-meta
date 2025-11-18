output "database_name" {
  description = "The name of the created database"
  value       = aws_db_instance.tenant_database.db_name
}

output "database_endpoint" {
  description = "The connection endpoint (hostname:port)"
  value       = aws_db_instance.tenant_database.endpoint
}

output "database_address" {
  description = "The hostname of the RDS instance"
  value       = aws_db_instance.tenant_database.address
}

output "database_port" {
  description = "The port of the RDS instance"
  value       = aws_db_instance.tenant_database.port
}

output "database_arn" {
  description = "The ARN of the RDS instance"
  value       = aws_db_instance.tenant_database.arn
}

output "database_id" {
  description = "The RDS instance identifier"
  value       = aws_db_instance.tenant_database.id
}

output "database_resource_id" {
  description = "The RDS Resource ID"
  value       = aws_db_instance.tenant_database.resource_id
}

output "master_username" {
  description = "The master username"
  value       = aws_db_instance.tenant_database.username
  sensitive   = true
}

output "master_password" {
  description = "The master password"
  value       = var.master_password
  sensitive   = true
}

output "parameter_group_name" {
  description = "The name of the DB parameter group"
  value       = aws_db_parameter_group.tenant_params.name
}

output "parameter_group_arn" {
  description = "The ARN of the DB parameter group"
  value       = aws_db_parameter_group.tenant_params.arn
}

