# 為每個子網建立 mount target
resource "aws_efs_mount_target" "efs_mount_targets" {
  count = length(data.aws_subnets.subnets.ids)
  file_system_id  = aws_efs_file_system.tenant_efs.id
  subnet_id       = data.aws_subnets.subnets.ids[count.index]
  security_groups = [aws_security_group.efs.id]
}
