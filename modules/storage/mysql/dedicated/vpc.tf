data "aws_vpc" "selected" {
  filter {
    name   = "tag:Name"
    values = [var.vpc_name]
  }
}

data "aws_subnets" "selected" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.selected.id]
  }
}

# Create DB subnet group for RDS
resource "aws_db_subnet_group" "tenant_db" {
  name       = "${local.db_identifier}-subnet-group"
  subnet_ids = data.aws_subnets.selected.ids

  tags = merge(
    local.all_tags,
    {
      Name = "${local.db_identifier}-subnet-group"
    }
  )
}

# Security group for RDS instance
resource "aws_security_group" "tenant_db" {
  name        = "${local.db_identifier}-sg"
  description = "Security group for tenant ${var.tenant_id} RDS instance"
  vpc_id      = data.aws_vpc.selected.id

  # Allow MySQL traffic from within VPC
  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.selected.cidr_block]
    description = "MySQL access from VPC"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = merge(
    local.all_tags,
    {
      Name = "${local.db_identifier}-sg"
    }
  )
}