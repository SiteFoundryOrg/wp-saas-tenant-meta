# 為每個子網建立 mount target
resource "aws_efs_mount_target" "efs_mount_targets" {
  for_each        = toset(var.subnets)
  file_system_id  = aws_efs_file_system.tenant_efs.id
  subnet_id       = each.value
  security_groups = [aws_security_group.efs.id]

  depends_on = [
    data.aws_subnets.subnets,
    aws_efs_file_system.tenant_efs,
    aws_security_group.efs
  ]
}
