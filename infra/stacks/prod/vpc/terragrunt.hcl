include {
  path = find_in_parent_folders()
}
terraform {
  source = "../../../infra/modules/vpc"
}
inputs = {
  project     = "backstage"
  environment = "prod"
  region      = "eu-west-1"
  vpc_cidr    = "10.0.0.0/16"
  az_count    = 3
}
