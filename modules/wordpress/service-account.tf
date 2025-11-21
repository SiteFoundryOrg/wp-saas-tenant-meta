locals {
  service_account_name = "wp-plugin-installer"
}

# Service Account for plugin installation job
resource "kubernetes_service_account" "wp_plugin_installer" {
  metadata {
    name      = local.service_account_name
    namespace = var.namespace
    labels = {
      "app"       = "wp-plugin-installer"
      "tenant-id" = var.tenant_id
    }
  }
  automount_service_account_token = true
}

# ClusterRole - allows access to pods across namespaces for plugin installation
resource "kubernetes_cluster_role" "wp_plugin_installer" {
  metadata {
    name = local.service_account_name
    labels = {
      "app"       = "wp-plugin-installer"
      "tenant-id" = var.tenant_id
    }
  }

  # Allow listing and getting pods (needed to find WordPress pods)
  rule {
    api_groups = [""]
    resources  = ["pods", "pods/log", "pods/status"]
    verbs      = ["get", "list", "watch"]
  }

  # Allow executing commands in pods (needed to run wp-cli commands)
  rule {
    api_groups = [""]
    resources  = ["pods/exec"]
    verbs      = ["create"]
  }

  # Allow checking namespaces (needed to verify namespace exists)
  rule {
    api_groups = [""]
    resources  = ["namespaces"]
    verbs      = ["get", "list"]
  }
}

# ClusterRoleBinding - binds the service account to the cluster role
resource "kubernetes_cluster_role_binding" "wp_plugin_installer" {
  metadata {
    name = local.service_account_name
    labels = {
      "app"       = "wp-plugin-installer"
      "tenant-id" = var.tenant_id
    }
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = kubernetes_cluster_role.wp_plugin_installer.metadata[0].name
  }

  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account.wp_plugin_installer.metadata[0].name
    namespace = var.namespace
  }
}