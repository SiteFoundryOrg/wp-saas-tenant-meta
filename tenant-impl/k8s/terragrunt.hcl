include "root" {
  path = find_in_parent_folders("terragrunt.hcl")
}

# 此層不需要額外配置，所有設定都在 root terragrunt.hcl 中

