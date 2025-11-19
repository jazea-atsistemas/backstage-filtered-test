terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      # Rango estable: compatible con el módulo de VPC (>=5.30)
      # y evitamos 6.x para no mezclar cosas raras.
      version = ">= 5.30.0, < 6.0.0"
    }
  }

  # IMPORTANTE: aquí NO declaramos backend "s3".
  # El backend lo gestiona Terragrunt con los -backend-config.
}
