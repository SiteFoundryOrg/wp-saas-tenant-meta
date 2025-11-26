module "wordpress-ingress" {
  source = "../../modules/routing"
  ingress_entry = {
    name         = "wordpress-ingress"
    namespace    = data.terraform_remote_state.k8s.outputs.kubernetes.namespace
    hosts        = local.ingress_hosts
    path         = "/"
    service_name = "wordpress"
    service_port = 80
  }
  tenant_id = var.tenant_config.tenant_id
}

