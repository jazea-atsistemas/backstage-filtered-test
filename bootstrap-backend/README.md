# Bootstrap backend remoto (S3 + DynamoDB)

Crea los recursos necesarios para almacenar el **Terraform state** en S3 y gestionar los **locks** con DynamoDB.

```bash
terraform init
terraform apply -auto-approve \
  -var='bucket_name=tekkion-tfstates' \
  -var='dynamodb_table=tekkion-tflock' \
  -var='region=eu-west-1'
```

Luego en la raíz del repo:

```bash
make init BACKEND=backend.hcl
make apply ENV=envs/dev.tfvars
```
