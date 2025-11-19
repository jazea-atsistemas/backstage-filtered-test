locals {
  project     = "backstage"
  environment = "dev"
  region      = "eu-west-1"

  vpc_cidr = "10.0.0.0/16"
  azs      = ["eu-west-1a", "eu-west-1b", "eu-west-1c"]

  private_subnets = [
    "10.0.1.0/24",
    "10.0.2.0/24",
    "10.0.3.0/24",
  ]

  public_subnets = [
    "10.0.101.0/24",
    "10.0.102.0/24",
    "10.0.103.0/24",
  ]

  k8s_version        = "1.34"
  node_instance_type = "t3.medium"
  node_min           = 1
  node_max           = 3
  node_desired       = 2
  capacity_type      = "ON_DEMAND"
}

remote_state {
  backend = "s3"

  config = {
    bucket         = "backstage-tfstates"
    key            = "eks/dev/${path_relative_to_include()}/terraform.tfstate"
    region         = local.region
    encrypt        = true
    dynamodb_table = "terraform-locks"
  }
}

inputs = {
  project            = local.project
  environment        = local.environment
  region             = local.region

  vpc_cidr           = local.vpc_cidr
  azs                = local.azs
  private_subnets    = local.private_subnets
  public_subnets     = local.public_subnets

  k8s_version        = local.k8s_version
  node_instance_type = local.node_instance_type
  node_min           = local.node_min
  node_max           = local.node_max
  node_desired       = local.node_desired
  capacity_type      = local.capacity_type
}