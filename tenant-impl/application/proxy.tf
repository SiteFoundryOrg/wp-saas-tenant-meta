# module "efs-proxy" {
#     source = "../../modules/storage/efs-proxy"
#     namespace = data.terraform_remote_state.k8s.outputs.kubernetes.namespace
#     efs_file_system_id = data.terraform_remote_state.foundation.outputs.efs_id
#     storage_class_name = data.terraform_remote_state.k8s.outputs.efs_storage_class_name
# }