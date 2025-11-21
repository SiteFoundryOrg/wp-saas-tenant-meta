apiVersion: batch/v1
kind: CronJob
metadata:
  name: install-plugins-job
  namespace: ${namespace}
spec:
  schedule: "0 0 * * *"
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: Never
          containers:
          - name: installer
            image: bitnami/wordpress:${wordpress_version}
            securityContext:
              runAsUser: 0        # 以 root 使用者執行
              runAsGroup: 0       # 以 root 群組執行
              allowPrivilegeEscalation: true
            command:
            - sh
            - -c
            - |
              curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar
              chmod +x wp-cli.phar
              mv wp-cli.phar /usr/local/bin/wp
              echo "WP-CLI installed"
              echo "$BUILDIN_PLUGIN_NAMES" | tr ',' '\n' | while read -r plugin; do
                echo "Installing plugin: $plugin"
                wp plugin install "$plugin" --activate --allow-root
                echo "Plugin installed: $plugin"
              done
              echo "All plugins installed"
              echo "Sleep 3600 seconds"
              sleep 3600
            env:
            - name: BUILDIN_PLUGIN_NAMES
              value: "${buildin_plugin_names}"
            # 加入 WordPress 資料庫環境變數
            - name: WORDPRESS_DB_HOST
              value: "${database_host}"  # 例如: mariadb.default.svc.cluster.local
            - name: WORDPRESS_DB_PORT_NUMBER
              value: "3306"
            - name: WORDPRESS_DB_NAME
              value: "${database_name}"
            - name: WORDPRESS_DB_USER
              value: "${database_user}"
            - name: WORDPRESS_DB_PASSWORD
              value: "${database_password}"
            volumeMounts:
            - name: wordpress-data
              mountPath: /bitnami
          volumes:
          - name: wordpress-data
            persistentVolumeClaim:
              claimName: "${existing_pvc_name}"