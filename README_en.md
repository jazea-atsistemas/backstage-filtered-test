# Backstage PoC on AWS EKS (Terraform + Terragrunt)

This repository provides all infrastructure required to deploy a
**Backstage** proof‑of‑concept on **Amazon EKS** using **Terraform +
Terragrunt**, with a remote backend stored in **S3 + DynamoDB**.

This version of the documentation has been **cleaned and updated** to
remove all references to the old *legacy* deployment.\
Only the **modular Terragrunt-based architecture** is documented.

------------------------------------------------------------------------

## 1. Architecture Overview

The infrastructure is composed of:

### **Networking**

-   Private VPC with:
    -   Public and private subnets across 3 AZs (`eu-west-1a/b/c`)
    -   Single NAT Gateway to minimize cost

### **EKS Cluster (terraform‑aws‑eks module)**

-   Kubernetes cluster running in `eu-west-1`
-   Managed node group using **t3.medium** instances
-   Enabled IRSA (**IAM Roles for Service Accounts**)

### **EKS Add-ons**

Managed using Terraform + Helm:

-   **AWS EBS CSI Driver** (EKS add-on)
-   **Default StorageClass using gp3**
-   **AWS Load Balancer Controller** (via Helm)\
    Enables ALB Ingress for Backstage and future workloads

### **Workload Layer (Backstage, Jenkins, etc.)**

Each platform workload is deployed through **separate Terragrunt
modules**, located under:

    infra/live/dev/<module-name>

------------------------------------------------------------------------

## 2. Repository Structure

    backstage/
    ├─ documentation/
    │  ├─ DEPLOY_GUIDE.md
    │  ├─ Workflow_steps.md
    │  └─ backstage_github_integration.md
    │
    ├─ infra/
    │  ├─ bootstrap-backend/                 # S3 backend creation
    │  ├─ live/
    │  │  └─ dev/
    │  │     ├─ terragrunt.hcl               # Global variables for dev
    │  │     ├─ vpc/
    │  │     ├─ eks/
    │  │     ├─ addons/
    │  │     └─ jenkins/                     # (to be added as workload module)
    │  ├─ modules/
    │  │  ├─ vpc/
    │  │  ├─ eks/
    │  │  └─ addons/
    │  │
    │  ├─ outputs.tf
    │  └─ versions.tf
    │
    ├─ .github/
    ├─ .yarn/
    └─ README.md

------------------------------------------------------------------------

## 3. Requirements

### **Local tools**

-   Terraform ≥ 1.6\
-   Terragrunt ≥ 0.55\
-   AWS CLI v2\
-   kubectl\
-   Helm 3

### **AWS environment**

``` bash
export AWS_PROFILE=dev
export AWS_REGION=eu-west-1
```

------------------------------------------------------------------------

## 4. Remote Terraform Backend (S3 + DynamoDB)

### Create S3 bucket

``` bash
cd infra/bootstrap-backend
terraform init
terraform apply -auto-approve   -var="bucket_name=backstage-tfstates"   -var="region=eu-west-1"
```

### DynamoDB lock table

The environment assumes a lock table named:

    terraform-locks

------------------------------------------------------------------------

## 5. Modular Deployment with Terragrunt

### **5.1 Deploy VPC**

``` bash
cd infra/live/dev/vpc
terragrunt init
terragrunt apply
```

### **5.2 Deploy EKS**

``` bash
cd ../eks
terragrunt init
terragrunt apply
```

### **5.3 Deploy Add-ons**

``` bash
cd ../addons
terragrunt init
terragrunt apply
```

Add-ons deployed:

-   EBS CSI Driver (EKS add-on)
-   gp3 default StorageClass
-   AWS Load Balancer Controller (Helm)

------------------------------------------------------------------------

## 6. Accessing the Cluster

``` bash
CLUSTER_NAME=$(terragrunt output -raw cluster_name)
REGION=$(terragrunt output -raw region)

aws eks update-kubeconfig   --name "$CLUSTER_NAME"   --region "$REGION"

kubectl get nodes
kubectl get sc
```

------------------------------------------------------------------------

## 7. Backstage + GitHub Integration

Full documentation:

    documentation/backstage_github_integration.md

Covers:

-   GitHub OAuth App configuration
-   `auth.providers.github`
-   `integrations.github` for backend API access
-   GitHub Discovery Provider for automatic catalog ingestion
-   Scaffolder GitHub publishing setup

------------------------------------------------------------------------

## 8. Deployment Validation

The following components have been validated in the EKS dev cluster:

1.  VPC creation, subnets, routing, NAT\
2.  EKS cluster and node groups\
3.  EBS CSI Driver operational\
4.  gp3 StorageClass set as default\
5.  AWS Load Balancer Controller running\
6.  Terraform S3 backend + DynamoDB locks functional

Detailed evidence available in:

    documentation/pruebas-despliegue-backstage-eks.pdf

------------------------------------------------------------------------

## 9. Recommended Improvements

-   Add additional environments (`stage`, `prod`)
-   Deploy Backstage via Helm using a dedicated module
-   Add Jenkins via module (`infra/modules/jenkins`)
-   Introduce GitOps with ArgoCD
-   Automate backend bootstrap (S3 + DynamoDB)

------------------------------------------------------------------------

## 10. Maintenance

Every change to infrastructure or platform workloads must update:

-   `README.md`
-   `documentation/*.md`
-   Deployment evidence files
