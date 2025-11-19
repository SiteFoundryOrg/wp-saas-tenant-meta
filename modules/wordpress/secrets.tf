
# Secret for database credentials
# Using kubernetes_secret instead of kubernetes_manifest to avoid stringData conversion issues
resource "kubernetes_secret" "wordpress_db_secret" {
  metadata {
    name      = "wordpress-db-secret-${var.tenant_id}"
    namespace = var.namespace
    labels = {
      app       = "wordpress"
      tenant-id  = var.tenant_id
    }
  }
  
  type = "Opaque"
  
  data = {
    password = base64encode(var.db_password)
  }
  
}

# Secret for SMTP credentials (conditional)
resource "kubernetes_secret" "wordpress_smtp_secret" {
  count = var.smtp_host != "" && var.smtp_password != "" ? 1 : 0
  
  metadata {
    name      = "wordpress-smtp-secret-${var.tenant_id}"
    namespace = var.namespace
    labels = {
      app       = "wordpress"
      tenant-id  = var.tenant_id
    }
  }
  
  type = "Opaque"
  
  data = {
    password = base64encode(var.smtp_password)
  }

}