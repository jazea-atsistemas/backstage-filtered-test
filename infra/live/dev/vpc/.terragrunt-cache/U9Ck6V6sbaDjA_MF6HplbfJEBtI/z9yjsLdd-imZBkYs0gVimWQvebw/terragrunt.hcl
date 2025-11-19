# live/dev/vpc/terragrunt.hcl

# Backend remoto para el estado del VPC
remote_state {
  backend = "s3"

  config = {
    bucket         = "backstage-tfstates"
    key            = "eks/dev/vpc/terraform.tfstate"
    region         = "eu-west-1"
    encrypt        = true
    dynamodb_table = "terraform-locks"
  }
}

terraform {
  source = "../../../modules/vpc"
}

# 🔑 Generamos un .tfvars en HCL (no JSON) para que Terraform tenga todas las vars
generate "vpc_vars" {
  path      = "terragrunt.auto.tfvars"
  if_exists = "overwrite_terragrunt"

  contents = <<EOF
project      = "backstage"
environment  = "dev"
region       = "eu-west-1"

vpc_cidr = "10.0.0.0/16"

azs = [
  "eu-west-1a",
  "eu-west-1b",
  "eu-west-1c",
]

private_subnets = [
  "10.0.1.0/24",
  "10.0.2.0/24",
  "10.0.3.0/24",
]

public_subnets = [
  "10.0.101.0/24",
  "10.0.102.0/24",
  "10.0.103.0/24",
]
EOF
}