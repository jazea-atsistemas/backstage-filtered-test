include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../modules/argocd"
}

dependency "eks" {
  config_path = "../eks"
}

dependency "dns" {
  config_path = "../../base/dns"
}

inputs = {
  eks_endpoint   = dependency.eks.outputs.cluster_endpoint
  eks_ca         = dependency.eks.outputs.cluster_certificate_authority_data
  eks_token = dependency.eks.outputs.cluster_auth_token
  namespace      = "monitoring"
  region         = "eu-west-1"
  zone_id        = dependency.dns.outputs.zone_id
  zone_name      = dependency.dns.outputs.zone_name
}
