include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../modules/n8n"
}

dependency "eks" {
  config_path = "../eks"
}

dependency "dns" {
  config_path = "../../base/dns"
}

inputs = {
  region                             = dependency.eks.outputs.region
  cluster_name                       = dependency.eks.outputs.cluster_name
  cluster_endpoint                   = dependency.eks.outputs.cluster_endpoint
  cluster_certificate_authority_data = dependency.eks.outputs.cluster_certificate_authority_data
  cluster_auth_token                 = dependency.eks.outputs.cluster_auth_token

  namespace    = "n8n"
  storage_size = "10Gi"
  zone_id      = dependency.dns.outputs.zone_id
  zone_name    = dependency.dns.outputs.zone_name
}

