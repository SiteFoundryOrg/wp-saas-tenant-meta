locals {
  ingress_host = "${var.tenant_config.tenant_id}.${var.routing_config.domain}"
}

module "wordpress-ingress" {
  source = "../modules/routing"
  ingress_entry = {
    name = "wordpress-ingress"
    namespace = module.k8s_env.namespace_name
    host = local.ingress_host
    path = "/"
    service_name = "wordpress"
    service_port = 80
  }
}

output "ingress_host" {
  value = local.ingress_host
}