module "wordpress-ingress" {
  source = "../../modules/routing"
  ingress_entry = {
    name = "wordpress-ingress"
    namespace = data.terraform_remote_state.infrastructure.outputs.kubernetes.namespace
    hosts = local.ingress_hosts
    path = "/"
    service_name = "wordpress"
    service_port = 80
  }
}

