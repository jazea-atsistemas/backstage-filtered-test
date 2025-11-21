include {
  path = find_in_parent_folders()
}

dependency "eks" {
  config_path = "../eks"
}

inputs = {
  region                             = dependency.eks.outputs.region
  cluster_name                       = dependency.eks.outputs.cluster_name
  cluster_endpoint                   = dependency.eks.outputs.cluster_endpoint
  cluster_certificate_authority_data = dependency.eks.outputs.cluster_certificate_authority_data
  cluster_auth_token                 = dependency.eks.outputs.cluster_auth_token
  oidc_provider_arn                  = dependency.eks.outputs.oidc_provider_arn
  oidc_issuer_url                    = dependency.eks.outputs.oidc_issuer_url
}

terraform {
  source = "../../../modules/addons"
}
