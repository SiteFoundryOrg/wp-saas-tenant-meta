resource "aws_efs_file_system" "tenant_efs" {
  creation_token = var.tenant_efs_name
  encrypted      = true
  tags = {
    Name      = var.tenant_efs_name
    ManagedBy = "Terraform"
    TenantID  = var.tenant_id
  }
}