

mysql-run:
	docker run --rm --name mysql-test \
	-e MYSQL_ROOT_PASSWORD=pass \
	-e MYSQL_ROOT_HOST=% \
	-p 3306:3306 \
	-d mysql:8 

apply:
	terraform apply -var-file=example.tfvars

refresh:
	terraform apply -refresh-only -var-file=example.tfvars


destroy:
	terraform destroy -var-file=example.tfvars

clear-pv:
	./clear-pv.sh