bucket         = "backstage-tfstates"
key            = "eks/dev/terraform.tfstate"
region         = "eu-west-1"
dynamodb_table = "backstage-tflock"
encrypt        = true
