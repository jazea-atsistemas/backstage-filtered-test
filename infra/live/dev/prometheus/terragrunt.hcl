include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../modules/prometheus"
}

dependency "eks" {
  config_path = "../eks"
}

inputs = {
  cluster_endpoint                   = dependency.eks.outputs.cluster_endpoint
  cluster_certificate_authority_data = dependency.eks.outputs.cluster_certificate_authority_data
  cluster_auth_token                 = dependency.eks.outputs.cluster_auth_token
  namespace                          = "monitoring"
  storage_size                       = "10Gi"
  region                             = "eu-west-1"
}
