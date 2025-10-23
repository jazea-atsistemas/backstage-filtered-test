# Guía de Despliegue — Backstage PoC en AWS EKS

Esta guía detalla todos los pasos necesarios para desplegar una infraestructura **EKS** con **Backstage**, **PostgreSQL** y **Ingress ALB**, usando Terraform y Helm.

---

## 1️⃣ Crear backend remoto (S3 + DynamoDB)

```bash
cd bootstrap-backend
terraform init
terraform apply -auto-approve \
  -var='bucket_name=backstage-tfstates' \
  -var='dynamodb_table=backstage-tflock' \
  -var='region=eu-west-1'
cd ..
```

Actualizar `backend.hcl` con los valores creados.

---

## 2️⃣ Inicializar Terraform con backend remoto

```bash
make init BACKEND=backend.hcl
```

---

## 3️⃣ Revisar configuración PoC

Archivo `envs/dev.tfvars`:

```hcl
project       = "backstage"
environment   = "dev"
region        = "eu-west-1"
node_instance_type = "t3.medium"
node_desired  = 2
backstage_host = "backstage.poc.example.com"
```

---

## 4️⃣ Desplegar infraestructura

```bash
make plan ENV=envs/dev.tfvars
make apply ENV=envs/dev.tfvars
```

Este despliegue creará:
- VPC + NAT
- EKS + Node Group (`t3.medium x2`)
- AWS Load Balancer Controller (IRSA)
- PostgreSQL (Bitnami)
- Backstage (Helm oficial con Ingress ALB)

---

## 5️⃣ Conectarse al cluster

```bash
aws eks update-kubeconfig --name $(terraform output -raw cluster_name) --region eu-west-1
kubectl get nodes
kubectl get pods -n backstage
```

---

## 6️⃣ Acceder a Backstage

```bash
kubectl get ingress -n backstage
```

El campo `ADDRESS` mostrará el dominio público del ALB.  
Crea un **CNAME DNS** que apunte a ese dominio.

Ejemplo:
```
backstage.poc.example.com → k8s-backstage-ingress-xxxxxxxx.elb.amazonaws.com
```

Accede desde el navegador:
```
https://backstage.poc.example.com
```

---

## 7️⃣ Destruir la infraestructura

```bash
make destroy ENV=envs/dev.tfvars
```

> ⚠️ El bucket S3 y la tabla DynamoDB no se eliminan automáticamente.

---

## 8️⃣ Coste estimado

| Recurso | Cantidad | Tipo | Coste/mes aprox |
|----------|-----------|------|------------------|
| EC2 `t3.medium` | 2 | Worker nodes | ~35 € |
| EKS control plane | 1 | Servicio | ~70 € |
| NAT Gateway | 1 | Red | ~35 € |
| ALB Ingress | 1 | Balanceador | ~20 € |
| EBS gp3 (20Gi) | 1 | Almacenamiento | ~2 € |
| **Total aproximado** | | | **~160 €/mes** |

---

## 9️⃣ Limpieza completa

```bash
make destroy ENV=envs/dev.tfvars
cd bootstrap-backend
terraform destroy -auto-approve
```
