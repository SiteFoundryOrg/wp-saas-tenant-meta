

resource "kubernetes_manifest" "ingress" {
 manifest = yamldecode(templatefile("${path.module}/ingress.yaml.tpl", {
  name = var.ingress_entry.name
  namespace = var.ingress_entry.namespace
  host = var.ingress_entry.host
  path = var.ingress_entry.path
  service_name = var.ingress_entry.service_name
  service_port = var.ingress_entry.service_port
 }))
}