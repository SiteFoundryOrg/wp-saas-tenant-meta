apply:
	cd foundation && terragrunt init && terragrunt apply
	cd k8s && terragrunt init && terragrunt apply
	cd application && terragrunt init && terragrunt apply

destroy:
	cd application && terragrunt init && terragrunt destroy
	cd k8s && terragrunt init && terragrunt destroy
	cd foundation && terragrunt init && terragrunt destroy
	