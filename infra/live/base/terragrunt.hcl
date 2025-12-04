locals {
  region      = "eu-west-1"
}

remote_state {
  backend = "s3"

  config = {
    bucket         = "backstage-tfstates"
    key            = "base/${path_relative_to_include()}/terraform.tfstate"
    region         = local.region
    encrypt        = true
    dynamodb_table = "terraform-locks"
  }
}

inputs = {
  region = local.region
}
