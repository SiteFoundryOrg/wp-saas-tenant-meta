resource "kubernetes_secret" "mysql_password" {
  metadata {
    name      = "mysql-password"
    namespace = var.namespace
  }
  data = {
    password = var.mysql_password
  }
}

resource "kubernetes_pod" "mysql_proxy" {
  metadata {
    name      = "mysql-proxy"
    namespace = var.namespace
    labels = {
      app = "mysql-proxy"
    }
  }

  spec {
    container {
      name  = "mysql"
      image = "mysql:8"

      command = ["/bin/bash"]
      args = [
        "-c",
        <<-EOT
          # 設定別名到 .bashrc
          echo "alias db='mysql -h ${var.mysql_host} -u ${var.mysql_user} -p\$MYSQL_PASSWORD'" >> ~/.bashrc
          
          # 建立便捷的連線腳本
          cat > /usr/local/bin/db << 'SCRIPT'
          #!/bin/bash
          mysql -h ${var.mysql_host} -u ${var.mysql_user} -p$MYSQL_PASSWORD "$@"
          SCRIPT
          chmod +x /usr/local/bin/db
          
          # 保持容器運行
          tail -f /dev/null
        EOT
      ]

      env {
        name = "MYSQL_PASSWORD"
        value_from {
          secret_key_ref {
            name = kubernetes_secret.mysql_password.metadata[0].name
            key  = "password"
          }
        }
      }

      env {
        name  = "MYSQL_HOST"
        value = var.mysql_host
      }

      env {
        name  = "MYSQL_USER"
        value = var.mysql_user
      }

      stdin = true
      tty   = true

      image_pull_policy = "IfNotPresent"
    }

    restart_policy = "Always"
  }

  depends_on = [
    kubernetes_secret.mysql_password
  ]
}