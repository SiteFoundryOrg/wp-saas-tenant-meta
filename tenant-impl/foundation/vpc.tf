data "aws_vpc" "vpc" {
  filter {
    name   = "tag:Name"
    values = [var.network_config.vpc_name]
  }
}


data "aws_subnets" "all" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.vpc.id]
  }
}