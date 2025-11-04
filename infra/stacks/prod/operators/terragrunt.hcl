include {
  path = find_in_parent_folders()
}
dependency "eks" {
  config_path = "../eks"
}
terraform {
  source = "../../../infra/modules/operators"
}
inputs = {
  project         = "backstage"
  environment     = "prod"
  region          = "eu-west-1"
  eks_cluster_name = dependency.eks.outputs.cluster_name
  eks_oidc_provider_arn = dependency.eks.outputs.oidc_provider_arn
}
