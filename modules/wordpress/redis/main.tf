resource "helm_release" "redis_cache_server" {
  name      = "redis"
  chart     = "${path.module}/helm"
  namespace = var.namespace
  values = [
    file("${path.module}/values.yaml")
  ]
}