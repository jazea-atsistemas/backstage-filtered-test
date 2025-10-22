output "cluster_name" {
  value       = module.eks.cluster_name
  description = "Nombre del cluster EKS"
}

output "region" {
  value       = var.region
  description = "Región AWS"
}

output "vpc_id" {
  value       = module.vpc.vpc_id
  description = "ID de la VPC"
}

output "private_subnets" {
  value       = module.vpc.private_subnets
  description = "Subredes privadas"
}

output "cluster_endpoint" {
  value       = module.eks.cluster_endpoint
  description = "Endpoint del cluster"
}

output "node_group_iam_role_arn" {
  value       = try(module.eks.eks_managed_node_groups["default"].iam_role_arn, null)
  description = "ARN del rol IAM de los nodos"
}
