locals {
  # Just read and clean the script - no indentation
  shell_script = base64encode(trimspace(file(var.shell_script_path)))
}

resource "kubernetes_manifest" "proxy_job" {
  manifest = yamldecode(templatefile("${path.module}/job.yaml.tpl", {
    name                 = var.name
    namespace            = var.namespace
    target_namespace     = var.target_namespace
    schedule             = var.schedule
    container_name       = var.container_name
    image                = var.image
    shell_script         = local.shell_script
    env                  = var.env
    service_account_name = var.service_account_name
    efs_pvc_name         = var.efs_pvc_name
    efs_mount_path       = var.efs_mount_path
  }))
}
