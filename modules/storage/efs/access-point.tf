locals {
  root_directory_path = "/tenant-${var.tenant_id}"
}

data "aws_efs_file_system" "main" {
  creation_token = var.efs_file_system_name
  tags = { Name = var.efs_file_system_name }
}

resource "aws_efs_access_point" "main" {
  file_system_id = data.aws_efs_file_system.main.id
  posix_user { 
    gid = 1000 
    uid = 1000
  }
  root_directory {
    path = local.root_directory_path
  }
}
