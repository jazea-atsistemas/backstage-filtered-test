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

  # Opcionales:
  namespace      = "jenkins"
  storage_size   = "50Gi"
  admin_user     = "admin"
  admin_password = SECRET-WAS-HERE # mejor pasarlo como TF_VAR_ o desde CI
}

terraform {
  source = "../../../modules/jenkins"
}