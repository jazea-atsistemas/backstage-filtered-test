include {
  path = find_in_parent_folders()
}

dependency "vpc" {
  config_path = "../vpc"

  # Para que no reviente si todavía no existe el state en S3
  mock_outputs = {
    vpc_id          = "vpc-00000000000000000"
    private_subnets = ["subnet-00000000000000000"]
  }
  mock_outputs_merge_with_state = true
}

terraform {
  source = "../../../modules/eks"
}

inputs = {
  project      = "backstage"
  environment  = "dev"
  region       = "eu-west-1"

  # ✅ Leemos directamente del state real de la VPC
  vpc_id          = dependency.vpc.outputs.vpc_id
  private_subnets = dependency.vpc.outputs.private_subnets

  # Parámetros del cluster EKS
  k8s_version        = "1.34"
  node_instance_type = "t3.medium"
  node_min           = 1
  node_max           = 3
  node_desired       = 2
  capacity_type      = "ON_DEMAND"
}