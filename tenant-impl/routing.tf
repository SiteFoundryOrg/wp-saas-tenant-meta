locals {
  ingress_hosts = [
    "${var.tenant_config.tenant_id}.${var.routing_config.domain}",
    var.routing_config.customers_domain
  ]
}

module "wordpress-ingress" {
  source = "../modules/routing"
  ingress_entry = {
    name = "wordpress-ingress"
    namespace = module.k8s_env.namespace_name
    hosts = local.ingress_hosts
    path = "/"
    service_name = "wordpress"
    service_port = 80
  }
}