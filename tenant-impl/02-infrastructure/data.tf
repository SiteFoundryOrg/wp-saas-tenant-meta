data "terraform_remote_state" "foundation" {
  backend = "s3"
  config = {
    bucket = "wp-saas-tenant-terraform-state"
    key    = "${var.tenant_config.tenant_id}/foundation/terraform.tfstate"
    region = "us-east-1"
  }
}

