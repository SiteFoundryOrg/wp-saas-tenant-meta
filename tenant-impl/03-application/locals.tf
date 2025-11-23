locals {
  ingress_hosts = [
    "${var.tenant_config.tenant_id}.${var.routing_config.domain}",
    var.routing_config.customers_domain
  ]
}

