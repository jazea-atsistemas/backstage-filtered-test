# Bootstrap backend remoto (S3 + native lock)

Crea los recursos necesarios para almacenar el **Terraform state** en S3 y gestionar los **locks** con s3 native lock de terraform.

```bash
terraform init
terraform apply -auto-approve \
  -var='bucket_name=tekkion-tfstates' \
  -var='region=eu-west-1'
```

Luego en la raíz del repo:

```bash
make init BACKEND=backend.hcl
make apply ENV=envs/dev.tfvars
```
