output "efs_access_point_id" {
  description = "The ID of the created EFS access point"
  value = aws_efs_access_point.main.id
}

output "efs_file_system_id" {
  description = "The ID of the EFS file system"
  value = data.aws_efs_file_system.main.id
}

output "efs_dns_name" {
  description = "The DNS name of the EFS file system for NFS mounting"
  value = "${data.aws_efs_file_system.main.id}.efs.${var.region}.amazonaws.com"
}

output "efs_root_directory_path" {
  description = "The root directory path configured in the EFS access point for NFS mounting"
  value = local.root_directory_path
}

