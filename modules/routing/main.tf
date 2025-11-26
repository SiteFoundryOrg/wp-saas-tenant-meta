resource "kubernetes_manifest" "middleware" {

  manifest = yamldecode(templatefile("${path.module}/middleware.yaml.tpl", {
    namespace    = var.ingress_entry.namespace
    tenant_id    = var.tenant_id
  }))
}

resource "kubernetes_manifest" "ingress" {
  manifest = yamldecode(templatefile("${path.module}/ingress.yaml.tpl", {
    name         = var.ingress_entry.name
    namespace    = var.ingress_entry.namespace
    hosts        = var.ingress_entry.hosts
    path         = var.ingress_entry.path
    service_name = var.ingress_entry.service_name
    service_port = var.ingress_entry.service_port
  }))

  depends_on = [kubernetes_manifest.middleware]
}