# Backstage PoC on AWS EKS (Terraform + Terragrunt)

Este repositorio contiene la infraestructura necesaria para desplegar
una **prueba de concepto de Backstage** sobre **Amazon EKS**, utilizando
**Terraform + Terragrunt** y un **backend remoto en S3**.

El objetivo principal es disponer de un entorno **dev** de bajo coste y
reproducible, que sirva como base para:

-   Probar Backstage como *Developer Portal / Internal Developer
    Platform*.
-   Validar la integración con GitHub (auth, catálogo, scaffolder,
    etc.).
-   Estandarizar el despliegue de la infraestructura EKS mediante IaC.

------------------------------------------------------------------------

## 1. Componentes que despliega la infraestructura

### Red y cómputo

-   **VPC privada** con:
    -   Subredes públicas y privadas en 3 AZs (`eu-west-1a/b/c`).
    -   **NAT Gateway único** para minimizar costes.
-   **EKS** (módulo oficial `terraform-aws-eks`):
    -   Cluster `dev` en `eu-west-1`.
    -   Node group con instancias **t3.medium** (mín./máx./desired
        configurables vía Terragrunt).
    -   Soporte para **IRSA / IAM Roles for Service Accounts**.

### Add-ons gestionados

-   **AWS EBS CSI Driver** como *EKS Add-on*.
-   **StorageClass `gp3`** marcada como *default*, con:
    -   `volume_binding_mode = WaitForFirstConsumer`.
    -   `reclaim_policy = Delete`.
    -   `allow_volume_expansion = true`.
-   **AWS Load Balancer Controller** via Helm:
    -   Despliegue en `kube-system`.
    -   Integración con IRSA.
    -   Soporte para **ALB Ingress** de las aplicaciones (incluido
        Backstage).

### Capa de aplicación (modo "legacy")

En la carpeta `infra/legacy` se mantiene un despliegue monolítico
(todo-en-uno) que, además de la VPC y el cluster EKS, instala:

-   **PostgreSQL (Bitnami)** en el namespace `backstage`.
-   **Backstage** usando el **Helm chart oficial**.
-   Ingress ALB apuntando al host configurado en `backstage_host`.

------------------------------------------------------------------------

## 2. Estructura del repositorio

``` text
backstage/
├─ documentation/
│  ├─ DEPLOY_GUIDE.md
│  ├─ Workflow_steps.md
│  └─ backstage_github_integration.md
│
├─ infra/
│  ├─ bootstrap-backend/
│  ├─ legacy/
│  ├─ live/
│  │  └─ dev/
│  │     ├─ terragrunt.hcl
│  │     ├─ vpc/
│  │     ├─ eks/
│  │     └─ addons/
│  ├─ modules/
│  │  ├─ vpc/
│  │  ├─ eks/
│  │  └─ addons/
│  ├─ Makefile
│  ├─ outputs.tf
│  └─ versions.tf
│
├─ .github/
├─ .yarn/
└─ README.md
```

------------------------------------------------------------------------

## 3. Requisitos previos

### Herramientas locales necesarias

-   Terraform ≥ 1.6\
-   Terragrunt ≥ 0.55\
-   AWS CLI v2\
-   kubectl\
-   Helm 3\
-   make (opcional)

### Variables AWS

``` bash
export AWS_PROFILE=dev
export AWS_REGION=eu-west-1
```

------------------------------------------------------------------------

## 4. Backend remoto Terraform (S3 + DynamoDB)

### 4.1 Crear bucket S3

``` bash
cd infra/bootstrap-backend
terraform init
terraform apply -auto-approve -var='bucket_name=backstage-tfstates' -var='region=eu-west-1'
```

### 4.2 Tabla DynamoDB

La tabla debe llamarse:

    terraform-locks

------------------------------------------------------------------------

## 5. Deploy con Terragrunt (estructura recomendada)

### 5.1 VPC

``` bash
cd infra/live/dev/vpc
terragrunt init
terragrunt apply
```

### 5.2 EKS

``` bash
cd ../eks
terragrunt init
terragrunt apply
```

### 5.3 Add-ons

``` bash
cd ../addons
terragrunt init
terragrunt apply
```

------------------------------------------------------------------------

## 6. Conectarse al cluster

``` bash
CLUSTER_NAME=$(terragrunt output -raw cluster_name)
REGION=$(terragrunt output -raw region)

aws eks update-kubeconfig --name "$CLUSTER_NAME" --region "$REGION"
kubectl get nodes
kubectl get sc
```

------------------------------------------------------------------------

## 7. Despliegue legacy (todo-en-uno)

``` bash
cd infra
make init BACKEND=legacy/backend.hcl
make plan ENV=legacy/envs/dev.tfvars
make apply ENV=legacy/envs/dev.tfvars
```

------------------------------------------------------------------------

## 8. Integración Backstage + GitHub

Documentación completa disponible en:

    documentation/backstage_github_integration.md

Incluye:

-   GitHub OAuth App\
-   Configuración `auth.providers.github`\
-   GitHub Discovery Provider\
-   Scaffolder + GitHub\
-   Integración backend GitHub

------------------------------------------------------------------------

## 9. Pruebas de despliegue validadas

1.  Creación del cluster y node groups.\
2.  EBS CSI Driver + gp3 como StorageClass por defecto.\
3.  AWS Load Balancer Controller operativo.\
4.  Backend remoto S3 funcionando correctamente.\
5.  Backstage + PostgreSQL desplegado correctamente (ruta legacy).

Evidencias adjuntas en:

    documentation/pruebas-despliegue-backstage-eks.pdf
