

apply-foundation:
	cd foundation && terragrunt init
	cd foundation && terragrunt apply -target=module.tenant-efs
	# cd foundation && terragrunt apply -target=module.mysql-shared-db
	# cd foundation && terragrunt apply -target=module.mysql-dedicated-db
	cd foundation && terragrunt apply -target=module.s3-bucket
	cd foundation && terragrunt apply -target=module.bucket-access

apply-k8s:
	cd k8s && terragrunt init
	cd k8s && terragrunt apply