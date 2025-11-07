############################
# Providers & Data sources #
############################

provider "aws" {
  region = var.region
}

data "aws_caller_identity" "current" {}

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  name = "${var.project}-${var.environment}"
  azs  = slice(data.aws_availability_zones.available.names, 0, var.az_count)

  private_subnets = [for i in range(var.az_count) : cidrsubnet(var.vpc_cidr, 4, i)]
  public_subnets  = [for i in range(var.az_count) : cidrsubnet(var.vpc_cidr, 4, i + 8)]
}

########
#  VPC #
########
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.5.0"

  name = "${local.name}-vpc"
  cidr = var.vpc_cidr

  azs             = local.azs
  private_subnets = local.private_subnets
  public_subnets  = local.public_subnets

  enable_nat_gateway   = true
  single_nat_gateway   = true
  enable_dns_hostnames = true
  enable_dns_support   = true

  public_subnet_tags = {
    "kubernetes.io/role/elb" = "1"
  }

  private_subnet_tags = {
    "kubernetes.io/role/internal-elb" = "1"
  }

  tags = {
    Project     = var.project
    Environment = var.environment
    Terraform   = "true"
  }
}

########
#  EKS #
########
resource "aws_launch_template" "nodes" {
  name = "backstage-eks-nodes"

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"    # IMDSv2
    http_put_response_hop_limit = 2             # <-- clave
  }
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.6.1"

  name               = local.name
  kubernetes_version = var.k8s_version

  addons = {
    coredns                = {}
    eks-pod-identity-agent = {
      before_compute = true
    }
    kube-proxy             = {}
    vpc-cni                = {
      before_compute = true
    }
  }

  endpoint_public_access  = true
  endpoint_private_access = false

  enable_cluster_creator_admin_permissions = true

  vpc_id                   = module.vpc.vpc_id
  subnet_ids               = module.vpc.private_subnets

  enable_irsa = true



  eks_managed_node_groups = {
    default = {
      min_size       = var.node_min
      max_size       = var.node_max
      desired_size   = var.node_desired
      instance_types = [var.node_instance_type]
      capacity_type  = var.capacity_type
      labels         = { "workload" = "general" }
      tags           = { Project = var.project, Environment = var.environment }
      metadata_options = {
        http_put_response_hop_limit = 2
      }
    }
  }

  tags = {
    Project     = var.project
    Environment = var.environment
    Terraform   = "true"
  }
}

#########################################
## Providers Kubernetes y Helm (EKS API) #
#########################################

data "aws_eks_cluster" "this" {
  name = module.eks.cluster_name
}

data "aws_eks_cluster_auth" "this" {
  name = module.eks.cluster_name
}

provider "kubernetes" {
  host                   = data.aws_eks_cluster.this.endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.this.certificate_authority[0].data)
  token                  = data.aws_eks_cluster_auth.this.token
}

provider "helm" {
  kubernetes = {
    host                   = data.aws_eks_cluster.this.endpoint
    cluster_ca_certificate = base64decode(data.aws_eks_cluster.this.certificate_authority[0].data)
    token                  = data.aws_eks_cluster_auth.this.token
  }
}

##############################
# IRSA + AWS LB Controller   #
##############################

module "lb_controller_irsa" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts"
  version = "~> 6.2.2"

  name                       = "${local.name}-alb-role"
  attach_load_balancer_controller_policy = true

  oidc_providers = {
    one = {
      provider_arn               = module.eks.oidc_provider_arn
      namespace_service_accounts = ["kube-system:aws-load-balancer-controller"]
    }
  }

  tags = { Project = var.project, Environment = var.environment }
}

resource "helm_release" "aws_load_balancer_controller" {
  name       = "aws-load-balancer-controller"
  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  namespace  = "kube-system"
  create_namespace = false

  values = [yamlencode({
    clusterName = module.eks.cluster_name
    region      = var.region
    serviceAccount = {
      create = true
      name   = "aws-load-balancer-controller"
      annotations = {
        "eks.amazonaws.com/role-arn" = module.lb_controller_irsa.arn
      }
    }
  })]

  depends_on = [module.eks, module.lb_controller_irsa]
}

##############################
# PostgreSQL (Bitnami)       #
##############################

resource "random_password" "postgres" {
  length  = 18
  special = false
}

resource "helm_release" "postgresql" {
  name       = "backstage-postgresql"
  repository = "https://charts.bitnami.com/bitnami"
  chart      = "postgresql"
  namespace  = "backstage"
  create_namespace = true

  values = [yamlencode({
    auth = {
      username = "backstage"
      password = random_password.postgres.result
      database = "backstage"
    }
    primary = {
      persistence = { enabled = true, size = "20Gi" }
      resources   = {
        requests = { cpu = "500m", memory = "1Gi" }
        limits   = { cpu = "1",    memory = "2Gi" }
      }
    }
  })]

  depends_on = [module.eks]
}

##############################
# Backstage (Helm chart)     #
##############################

resource "helm_release" "backstage" {
  name       = "backstage"
  repository = "https://backstage.github.io/charts"
  chart      = "backstage"
  namespace  = "backstage"
  create_namespace = true

  values = [yamlencode({
    image = {
      registry   = "ghcr.io"
      repository = "backstage/backstage"
      tag        = "latest"
      pullPolicy = "IfNotPresent"
    }
    replicaCount = 1
    resources = {
      requests = { cpu = "500m", memory = "1500Mi" }
      limits   = { cpu = "1",    memory = "2Gi" }
    }

    appConfig = {
      app = { baseUrl = "https://${var.backstage_host}" }
      backend = {
        baseUrl = "https://${var.backstage_host}"
        database = {
          client = "pg"
          connection = {
            host     = "backstage-postgresql"
            port     = 5432
            user     = "backstage"
            password = random_password.postgres.result
            database = "backstage"
          }
        }
      }
    }

    ingress = {
      enabled    = true
      className  = "alb"
      annotations = {
        "kubernetes.io/ingress.class"               = "alb"
        "alb.ingress.kubernetes.io/scheme"          = "internet-facing"
        "alb.ingress.kubernetes.io/target-type"     = "ip"
        "alb.ingress.kubernetes.io/listen-ports"    = "[{\"HTTP\": 80}]"
      }
      hosts = [{
        host  = var.backstage_host
        paths = [ { path = "/", pathType = "Prefix" } ]
      }]
    }
  })]

  depends_on = [module.eks, helm_release.postgresql, helm_release.aws_load_balancer_controller]
}
