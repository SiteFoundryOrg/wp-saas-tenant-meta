
# EFS 專用的安全組
resource "aws_security_group" "efs" {
  name        = "${var.vpc_name}-efs-sg-${var.tenant_id}"
  description = "Security group for EFS mount targets"
  vpc_id      = data.aws_vpc.vpc.id

  ingress {
    description = "NFS from VPC"
    from_port   = 2049
    to_port     = 2049
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.vpc.cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge({
    Name = "${var.vpc_name}-efs-sg"
  })
}