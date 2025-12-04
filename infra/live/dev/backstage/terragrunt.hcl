include {
  path = find_in_parent_folders()
}

dependency "eks" {
  config_path = "../eks"
}

dependency "vpc" {
  config_path = "../vpc"
}

dependency "dns" {
  config_path = "../../base/dns"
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
  zone_id         = dependency.dns.outputs.zone_id
  zone_name       = dependency.dns.outputs.zone_name
  app_config      = yamldecode(file("${get_terragrunt_dir()}/app-config.yaml"))
}
