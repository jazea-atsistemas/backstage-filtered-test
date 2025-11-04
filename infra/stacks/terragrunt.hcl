# Root Terragrunt configuration
remote_state {
  backend = "s3"
  config = {
    bucket         = "your-terraform-state-bucket"
    key            = "backstage/${path_relative_to_include()}/terraform.tfstate"
    region         = "eu-west-1"
    encrypt        = true
    dynamodb_table = "your-terraform-lock-table"
  }
}

# You can add common inputs or provider blocks here if needed
