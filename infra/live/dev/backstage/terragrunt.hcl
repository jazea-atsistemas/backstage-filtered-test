include {
  path = find_in_parent_folders()
}
dependency "eks" {
  config_path = "../eks"
}
dependency "vpc" {
  config_path = "../vpc"
}
terraform {
  source = "../../../modules/backstage"
}
inputs = {
  project         = "backstage"
  environment     = "dev"
  region          = "eu-west-1"
  backstage_host  = "backstage.poc.example.com"
  eks_endpoint    = dependency.eks.outputs.cluster_endpoint
  eks_ca          = dependency.eks.outputs.cluster_certificate_authority_data
  eks_token       = dependency.eks.outputs.cluster_auth_token
}
