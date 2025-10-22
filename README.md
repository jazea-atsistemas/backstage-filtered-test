# Proyecto Terraform: EKS + Backstage PoC con Backend Remoto

Este repositorio despliega un **cluster de Kubernetes (EKS)** en AWS optimizado para una **PoC de Backstage**, con recursos mínimos y costes controlados.

Incluye:
- VPC privada con NAT Gateway único
- EKS + Node group económico (t3.medium x2)
- IRSA + AWS Load Balancer Controller (ALB Ingress)
- PostgreSQL (Bitnami) + almacenamiento persistente (20Gi)
- Backstage (Helm chart oficial)
- Backend remoto (S3 + DynamoDB) para Terraform state

---

## Requisitos
- Terraform >= 1.6
- Helm >= 3.10
- AWS CLI + kubectl configurados
- Permisos AWS: EKS, EC2, IAM, VPC, S3, DynamoDB, CloudFormation

---

## Pasos rápidos
```bash
# Crear backend remoto (opcional)
cd bootstrap-backend
terraform init
terraform apply -auto-approve \
  -var='bucket_name=backstage-tfstates' \
  -var='dynamodb_table=backstage-tflock' \
  -var='region=eu-west-1'
cd ..

# Inicializar Terraform con backend remoto
make init BACKEND=backend.hcl

# Desplegar PoC Backstage
make apply ENV=envs/dev.tfvars

# Conectarse al cluster
aws eks update-kubeconfig --name $(terraform output -raw cluster_name) --region $(terraform output -raw region)
kubectl get pods -n backstage
```
