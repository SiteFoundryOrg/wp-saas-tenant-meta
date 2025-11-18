output "efs_access_point_id" {
  description = "The ID of the created EFS access point"
  value = aws_efs_access_point.main.id
}


