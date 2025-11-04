include {
  path = find_in_parent_folders()
}
dependency "vpc" {
  config_path = "../vpc"
}
terraform {
  source = "../../../infra/modules/eks"
}
inputs = {
  project            = "backstage"
  environment        = "prod"
  region             = "eu-west-1"
  k8s_version        = "1.34"
  node_instance_type = "t3.medium"
  node_min           = 0
  node_max           = 3
  node_desired       = 1
  capacity_type      = "ON_DEMAND"
  vpc_id             = dependency.vpc.outputs.vpc_id
  private_subnets    = dependency.vpc.outputs.private_subnets
}
