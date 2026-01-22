include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../modules/grafana"
}

dependency "eks" {
  config_path = "../eks"
}

dependency "dns" {
  config_path = "../../base/dns"
}

inputs = {
  cluster_endpoint                   = dependency.eks.outputs.cluster_endpoint
  cluster_certificate_authority_data = dependency.eks.outputs.cluster_certificate_authority_data
  cluster_auth_token                 = dependency.eks.outputs.cluster_auth_token
  namespace                          = "monitoring"
  storage_size                       = "5Gi"
  admin_password                     = SECRET-WAS-HERE
  region                             = "eu-west-1"
  zone_id         = dependency.dns.outputs.zone_id
  zone_name       = dependency.dns.outputs.zone_name
}
