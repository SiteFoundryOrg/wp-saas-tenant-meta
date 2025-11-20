# K8s Environment Module
# 為每個 tenant 創建獨立的 Kubernetes 運行環境
# 包含 namespace、resource quota、network policy、limit range、RBAC 等

# 1. Namespace - 租戶隔離的核心
resource "kubernetes_namespace" "tenant" {
  metadata {
    name = local.namespace_name
    labels = var.labels
    annotations = var.annotations
  }
}

# 2. Resource Quota - 資源配額限制
resource "kubernetes_resource_quota" "tenant" {
  depends_on = [ kubernetes_namespace.tenant ]
  metadata {
    name      = "${var.tenant_id}-quota"
    namespace = local.namespace_name
  }

  spec {
    hard = {
      # CPU 和記憶體限制
      "requests.cpu"    = var.cpu_request
      "requests.memory" = var.memory_request
      "limits.cpu"      = var.cpu_limit
      "limits.memory"   = var.memory_limit

      # 儲存配額
      "requests.storage"                               = var.storage_request
      "persistentvolumeclaims"                         = var.max_pvc_count
      "requests.ephemeral-storage"                     = var.ephemeral_storage_request
      "limits.ephemeral-storage"                       = var.ephemeral_storage_limit

      # Pod 和 Service 數量限制
      "pods"                    = var.max_pods
      "services"                = var.max_services
      "services.loadbalancers"  = var.max_loadbalancers
      "services.nodeports"      = var.max_nodeports

      # ConfigMaps 和 Secrets
      "configmaps" = var.max_configmaps
      "secrets"    = var.max_secrets
    }
  }
}

# 3. Limit Range - 預設和邊界資源限制
resource "kubernetes_limit_range" "tenant" {
  depends_on = [ kubernetes_namespace.tenant ]
  metadata {
    name      = "${var.tenant_id}-limits"
    namespace = local.namespace_name
  }

  spec {
    # Container 層級的限制
    limit {
      type = "Container"
      
      # 預設值（如果 Pod 沒有指定）
      default = {
        cpu    = var.container_default_cpu_limit
        memory = var.container_default_memory_limit
      }

      default_request = {
        cpu    = var.container_default_cpu_request
        memory = var.container_default_memory_request
      }

      # 最大和最小值
      max = {
        cpu    = var.container_max_cpu
        memory = var.container_max_memory
      }

      min = {
        cpu    = var.container_min_cpu
        memory = var.container_min_memory
      }
    }

    # Pod 層級的限制
    limit {
      type = "Pod"
      
      max = {
        cpu    = var.pod_max_cpu
        memory = var.pod_max_memory
      }

      min = {
        cpu    = var.pod_min_cpu
        memory = var.pod_min_memory
      }
    }

    # PVC 儲存限制
    limit {
      type = "PersistentVolumeClaim"
      
      max = {
        storage = var.pvc_max_storage
      }

      min = {
        storage = var.pvc_min_storage
      }
    }
  }

  # 忽略 CPU 格式的等價變化 (例如 "1" vs "1000m")
  # Kubernetes 會自動正規化這些值，但 Terraform 會認為它們不同
  lifecycle {
    ignore_changes = [
      spec[0].limit[0].max["cpu"],
      spec[0].limit[0].min["cpu"],
      spec[0].limit[0].default["cpu"],
      spec[0].limit[0].default_request["cpu"],
      spec[0].limit[1].max["cpu"],
      spec[0].limit[1].min["cpu"],
    ]
  }
}

# 4. Network Policy - 網路隔離
resource "kubernetes_network_policy" "deny_all_ingress" {
  depends_on = [ kubernetes_namespace.tenant ]
  count = var.enable_network_policy ? 1 : 0

  metadata {
    name      = "${var.tenant_id}-deny-all-ingress"
    namespace = kubernetes_namespace.tenant.metadata[0].name
  }

  spec {
    pod_selector {}

    policy_types = ["Ingress"]

    # 預設拒絕所有 ingress 流量
  }
}

resource "kubernetes_network_policy" "allow_same_namespace" {
  depends_on = [ kubernetes_namespace.tenant ]
  count = var.enable_network_policy ? 1 : 0

  metadata {
    name      = "${var.tenant_id}-allow-same-namespace"
    namespace = local.namespace_name
  }

  spec {
    pod_selector {}

    policy_types = ["Ingress", "Egress"]

    # 允許同一個 namespace 內的通訊
    ingress {
      from {
        pod_selector {}
      }
    }

    egress {
      to {
        pod_selector {}
      }
    }
  }
}

resource "kubernetes_network_policy" "allow_dns" {
  depends_on = [ kubernetes_namespace.tenant ]
  count = var.enable_network_policy ? 1 : 0

  metadata {
    name      = "${var.tenant_id}-allow-dns"
    namespace = local.namespace_name
  }

  spec {
    pod_selector {}

    policy_types = ["Egress"]

    # 允許訪問 DNS（kube-dns/CoreDNS）
    egress {
      to {
        namespace_selector {
          match_labels = {
            "name" = "kube-system"
          }
        }
      }

      ports {
        protocol = "UDP"
        port     = "53"
      }

      ports {
        protocol = "TCP"
        port     = "53"
      }
    }
  }
}

resource "kubernetes_network_policy" "allow_ingress_controller" {
  depends_on = [ kubernetes_namespace.tenant ]
  count = var.enable_network_policy && var.allow_ingress ? 1 : 0

  metadata {
    name      = "${var.tenant_id}-allow-ingress"
    namespace = local.namespace_name
  }

  spec {
    pod_selector {}

    policy_types = ["Ingress"]

    # 允許來自 ingress controller 的流量
    ingress {
      from {
        namespace_selector {
          match_labels = {
            "name" = var.ingress_namespace
          }
        }
      }
    }
  }
}

# 5. Service Account - 租戶專用的 SA
resource "kubernetes_service_account" "tenant" {
  depends_on = [ kubernetes_namespace.tenant ]
  metadata {
    name      = "${var.tenant_id}-sa"
    namespace = local.namespace_name

    labels = {
      "tenant-id" = var.tenant_id
    }
  }

  automount_service_account_token = var.automount_sa_token
}

# 6. Role - 定義租戶在其 namespace 內的權限
resource "kubernetes_role" "tenant" {
  depends_on = [ kubernetes_namespace.tenant ]
  metadata {
    name      = "${var.tenant_id}-role"
    namespace = local.namespace_name
  }

  # 允許的操作（可根據需要調整）
  rule {
    api_groups = [""]
    resources  = ["pods", "pods/log", "pods/status"]
    verbs      = ["get", "list", "watch"]
  }

  rule {
    api_groups = [""]
    resources  = ["services", "configmaps", "secrets"]
    verbs      = ["get", "list", "watch", "create", "update", "patch"]
  }

  rule {
    api_groups = ["apps"]
    resources  = ["deployments", "statefulsets"]
    verbs      = ["get", "list", "watch"]
  }
}

# 7. RoleBinding - 綁定 SA 和 Role
resource "kubernetes_role_binding" "tenant" {
  depends_on = [ kubernetes_namespace.tenant ]
  metadata {
    name      = "${var.tenant_id}-rolebinding"
    namespace = local.namespace_name
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Role"
    name      = kubernetes_role.tenant.metadata[0].name
  }

  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account.tenant.metadata[0].name
    namespace = local.namespace_name
  }
}

# 8. Pod Security - 設定 Pod Security Admission
resource "kubernetes_labels" "pod_security" {
  depends_on = [ kubernetes_namespace.tenant ]
  api_version = "v1"
  kind        = "Namespace"
  
  metadata {
    name = local.namespace_name
  }

  labels = {
    "pod-security.kubernetes.io/enforce" = var.pod_security_standard
    "pod-security.kubernetes.io/audit"   = var.pod_security_standard
    "pod-security.kubernetes.io/warn"    = var.pod_security_standard
  }
}

# 9. Priority Class (可選) - 為不同 tier 設定優先級
resource "kubernetes_priority_class" "tenant" {
  depends_on = [ kubernetes_namespace.tenant ]
  count = var.create_priority_class ? 1 : 0

  metadata {
    name = "${var.tenant_id}-priority"
  }

  value             = var.priority_value
  global_default    = false
  description       = "Priority class for tenant ${var.tenant_id}"
  preemption_policy = var.preemption_policy
}

