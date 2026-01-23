include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../modules/otel-collector"
}

dependency "eks" {
  config_path = "../eks"
}

dependency "tempo" {
  config_path = "../tempo"
}

inputs = {
  cluster_endpoint                   = dependency.eks.outputs.cluster_endpoint
  cluster_certificate_authority_data = dependency.eks.outputs.cluster_certificate_authority_data
  cluster_auth_token                 = dependency.eks.outputs.cluster_auth_token
  
  namespace      = "monitoring"
  tempo_endpoint = dependency.tempo.outputs.tempo_otlp_grpc_endpoint
  region         = "eu-west-1"
}
