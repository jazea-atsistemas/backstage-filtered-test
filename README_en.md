# Backstage PoC on AWS EKS (Terraform + Terragrunt)

This repository contains the infrastructure required to deploy a **proof
of concept of Backstage** on **Amazon EKS**, using **Terraform +
Terragrunt** and a **remote backend in S3**.

The main objective is to provide a reproducible, low-cost **dev
environment** that serves as a foundation for:

-   Testing Backstage as a *Developer Portal / Internal Developer
    Platform*.
-   Validating integration with GitHub (auth, catalog, scaffolder,
    etc.).
-   Standardizing EKS infrastructure deployment using IaC.

------------------------------------------------------------------------

## 1. Components deployed by the infrastructure

### Networking and compute

-   **Private VPC** with:
    -   Public and private subnets across 3 AZs (`eu-west-1a/b/c`).
    -   **Single NAT Gateway** to minimize cost.
-   **EKS** (official `terraform-aws-eks` module):
    -   `dev` cluster in `eu-west-1`.
    -   Node group using **t3.medium** instances (min/max/desired
        configurable via Terragrunt).
    -   Full support for **IRSA / IAM Roles for Service Accounts**.

### Managed add-ons

-   **AWS EBS CSI Driver** deployed as an *EKS Add-on*.
-   **`gp3` StorageClass** set as default, with:
    -   `volume_binding_mode = WaitForFirstConsumer`
    -   `reclaim_policy = Delete`
    -   `allow_volume_expansion = true`
-   **AWS Load Balancer Controller** via Helm:
    -   Installed in `kube-system`
    -   IRSA integration
    -   Provides **ALB Ingress** support for workloads (including
        Backstage)

### Application layer (legacy mode)

The `infra/legacy` folder contains a monolithic deployment (all-in-one)
that installs:

-   **PostgreSQL (Bitnami)** in the `backstage` namespace
-   **Backstage** using the official Helm chart
-   ALB Ingress configured for the given `backstage_host`

> ⚠️ The legacy workflow is maintained for backward compatibility and
> quick PoCs.\
> The recommended approach going forward is the modular Terragrunt
> structure under `infra/live`.

------------------------------------------------------------------------

## 2. Repository structure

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

## 3. Prerequisites

### Local tools

-   Terraform ≥ 1.6\
-   Terragrunt ≥ 0.55\
-   AWS CLI v2\
-   kubectl\
-   Helm 3\
-   make (optional)

### AWS environment variables

``` bash
export AWS_PROFILE=dev
export AWS_REGION=eu-west-1
```

------------------------------------------------------------------------

## 4. Terraform remote backend (S3 + DynamoDB)

### 4.1 Create the S3 bucket

``` bash
cd infra/bootstrap-backend
terraform init
terraform apply -auto-approve -var='bucket_name=backstage-tfstates' -var='region=eu-west-1'
```

### 4.2 DynamoDB table for Terraform locks

Must exist under the name:

    terraform-locks

------------------------------------------------------------------------

## 5. Deploying with Terragrunt (recommended structure)

### 5.1 Deploy VPC

``` bash
cd infra/live/dev/vpc
terragrunt init
terragrunt apply
```

### 5.2 Deploy EKS

``` bash
cd ../eks
terragrunt init
terragrunt apply
```

### 5.3 Deploy add-ons

``` bash
cd ../addons
terragrunt init
terragrunt apply
```

------------------------------------------------------------------------

## 6. Connect to the cluster

``` bash
CLUSTER_NAME=$(terragrunt output -raw cluster_name)
REGION=$(terragrunt output -raw region)

aws eks update-kubeconfig --name "$CLUSTER_NAME" --region "$REGION"
kubectl get nodes
kubectl get sc
```

------------------------------------------------------------------------

## 7. Legacy (all‑in‑one) deployment

``` bash
cd infra
make init BACKEND=legacy/backend.hcl
make plan ENV=legacy/envs/dev.tfvars
make apply ENV=legacy/envs/dev.tfvars
```

------------------------------------------------------------------------

## 8. Backstage + GitHub integration

Full documentation is available at:

    documentation/backstage_github_integration.md

Includes:

-   GitHub OAuth App\
-   `auth.providers.github` configuration\
-   GitHub Discovery Provider\
-   Scaffolder GitHub publishing\
-   Backend `integrations.github` configuration

------------------------------------------------------------------------

## 9. Deployment validation tests

Validated items:

1.  EKS cluster + node group creation\
2.  EBS CSI Driver working with gp3 default SC\
3.  AWS Load Balancer Controller operational\
4.  Terraform remote backend working correctly\
5.  Backstage + PostgreSQL deployed (legacy mode)

Evidences stored at:

    documentation/pruebas-despliegue-backstage-eks.pdf
