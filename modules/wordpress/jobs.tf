
locals {
  job_runner_image = "ghcr.io/sitefoundryorg/wordpress-job-runner"
  protect_plugins_php_file_content = base64encode(file("${path.module}/protect-plugins.php"))
}



module "backup" {
  source               = "../k8s/job"
  name                 = "backup-${substr(var.tenant_id, 0, 8)}"
  namespace            = var.namespace
  service_account_name = local.service_account_name
  schedule             = "0 0 * * *"
  container_name       = "backup"
  image                = local.job_runner_image
  shell_script_path    = "${path.module}/backup.sh"
  env = {
    NAMESPACE             = var.namespace
    AWS_ACCESS_KEY_ID     = var.s3_access_key_id
    AWS_SECRET_ACCESS_KEY = var.s3_secret_access_key
    AWS_BUCKET            = var.s3_bucket
    AWS_DEFAULT_REGION    = var.s3_default_region
    TENANT_ID             = var.tenant_id
  }
  depends_on = [
    kubernetes_service_account.wp_k8s_operator
  ]
}

# Initial plugin installation job - runs once during deployment
module "install-must-use-plugins-init" {
  source               = "../k8s/onetime-job"
  name                 = "install-must-use-plugins-init-${substr(var.tenant_id, 0, 8)}"
  namespace            = var.namespace
  service_account_name = local.service_account_name
  container_name       = "install-must-use-plugins-init"
  image                = local.job_runner_image
  shell_script_path    = "${path.module}/install-must-use-plugins.sh"
  env = {
    NAMESPACE                     = var.namespace
    GITHUB_PERSONAL_ACCESS_TOKEN = var.github_personal_access_token
    REDIS_HOST                    = module.redis_cache_server.redis_service_name
    BASE64_PROTECT_PLUGINS_PHP_FILE_CONTENT = local.protect_plugins_php_file_content
  }
  depends_on = [
    kubernetes_service_account.wp_k8s_operator,
    helm_release.wordpress
  ]
}

# Recurring plugin installation job - runs weekly
module "install-must-use-plugins" {
  source               = "../k8s/job"
  name                 = "install-must-use-plugins-${substr(var.tenant_id, 0, 8)}"
  namespace            = var.namespace
  service_account_name = local.service_account_name
  schedule             = "0 2 * * 0"  # Weekly on Sunday at 2 AM
  container_name       = "install-must-use-plugins"
  image                = local.job_runner_image
  shell_script_path    = "${path.module}/install-must-use-plugins.sh"
  env = {
    NAMESPACE                     = var.namespace
    GITHUB_PERSONAL_ACCESS_TOKEN = var.github_personal_access_token
    REDIS_HOST                    = module.redis_cache_server.redis_service_name
    BASE64_PROTECT_PLUGINS_PHP_FILE_CONTENT = local.protect_plugins_php_file_content
  }
  depends_on = [
    kubernetes_service_account.wp_k8s_operator,
    module.install-must-use-plugins-init  # Ensure init job completes first
  ]
}

module "sleep" {
  source               = "../k8s/job"
  name                 = "sleep-${substr(var.tenant_id, 0, 8)}"
  namespace            = var.namespace
  service_account_name = local.service_account_name
  schedule             = "0 2 1 1 *" # run once a year on January 1st at 2 AM
  container_name       = "sleep"
  image                = local.job_runner_image
  shell_script_path    = "${path.module}/sleep.sh"
  depends_on = [
    kubernetes_service_account.wp_k8s_operator
  ]

  efs_pvc_name         = var.existing_pvc_name
  efs_mount_path       = "/mnt/efs"
}