data "aws_region" "current" {
  provider = aws.us
}

data "terraform_remote_state" "foundation" {
  backend = "s3"
  config = {
    bucket = var.bucket_name
    key    = "${var.tenant_config.tenant_id}/foundation/terraform.tfstate"
    region = data.aws_region.current.name
  }
}

data "terraform_remote_state" "k8s" {
  backend = "s3"
  config = {
    bucket = var.bucket_name
    key    = "${var.tenant_config.tenant_id}/k8s/terraform.tfstate"
    region = data.aws_region.current.name
  }
}

