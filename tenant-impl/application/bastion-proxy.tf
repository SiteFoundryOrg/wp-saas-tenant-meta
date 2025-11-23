module "mysql-bastion-proxy" {
  source         = "../../modules/k8s/bastion-proxy"
  namespace      = data.terraform_remote_state.k8s.outputs.kubernetes.namespace
  mysql_host     = data.terraform_remote_state.foundation.outputs.database.host
  mysql_user     = data.terraform_remote_state.foundation.outputs.database.username
  mysql_password = data.terraform_remote_state.foundation.outputs.database.password
}

