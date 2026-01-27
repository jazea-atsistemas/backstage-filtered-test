include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../modules/n8n"
}

dependency "eks" {
  config_path = "../eks"
  
  mock_outputs = {
    region                             = "eu-west-1"
    cluster_name                       = "backstage-dev-eks"
    cluster_endpoint                   = "https://example.com"
    cluster_certificate_authority_data = "YmFzZTY0"
    cluster_auth_token                 = "token"
  }
  mock_outputs_merge_with_state = true
}



inputs = {
  region                             = dependency.eks.outputs.region
  cluster_name                       = dependency.eks.outputs.cluster_name
  cluster_endpoint                   = dependency.eks.outputs.cluster_endpoint
  cluster_certificate_authority_data = dependency.eks.outputs.cluster_certificate_authority_data
  cluster_auth_token                 = dependency.eks.outputs.cluster_auth_token

  namespace    = "n8n"
  storage_size = "10Gi"
}

