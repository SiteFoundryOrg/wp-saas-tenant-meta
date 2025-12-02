
locals {
  job_runner_image = "ghcr.io/sitefoundryorg/wordpress-job-runner"
}
module "install-wp-plugins" {
  source               = "../k8s/job"
  name                 = "install-wp-plugins-${substr(var.tenant_id, 0, 8)}"
  namespace            = var.namespace
  service_account_name = local.service_account_name
  schedule             = "0 0 * * *"
  container_name       = "install-wp-plugins"
  image                = local.job_runner_image
  shell_script_path    = "${path.module}/install-wp-plugins.sh"
  env = {
    NAMESPACE    = var.namespace
    PLUGIN_NAMES = local.buildin_plugin_names
  }

  depends_on = [
    kubernetes_service_account.wp_k8s_operator
  ]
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
  }
  depends_on = [
    kubernetes_service_account.wp_k8s_operator
  ]
}