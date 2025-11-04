provider "aws" {
  region = var.region
}
locals {
  name = "${var.project}-${var.environment}"
}
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.6.1"
  name               = local.name
  kubernetes_version = var.k8s_version
  addons = {
    coredns                = {}
    eks-pod-identity-agent = { before_compute = true }
    kube-proxy             = {}
    vpc-cni                = { before_compute = true }
  }
  endpoint_public_access  = true
  endpoint_private_access = false
  enable_cluster_creator_admin_permissions = true
  vpc_id     = var.vpc_id
  subnet_ids = var.private_subnets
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
    }
  }
  tags = {
    Project     = var.project
    Environment = var.environment
    Terraform   = "true"
  }
}
output "cluster_name" {
  value = module.eks.cluster_name
}
output "oidc_provider_arn" {
  value = module.eks.oidc_provider_arn
}
