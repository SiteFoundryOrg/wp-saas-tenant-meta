data "aws_vpc" "vpc" {
    
provider = aws.tw
filter {
    name   = "tag:Name"
    values = [var.network_config.vpc_name]
}
}

data "aws_subnets" "subnets" {
  provider = aws.tw
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.vpc.id]
  }
}
