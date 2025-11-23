module "storage-class" {
  source             = "./storage-class"
  efs_file_system_id = var.efs_file_system_id
  uid                = var.uid
  gid                = var.gid
  storage_class_name = var.storage_class_name
}