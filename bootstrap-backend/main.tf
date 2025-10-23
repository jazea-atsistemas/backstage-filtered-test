provider "aws" {
  region = var.region
}

resource "aws_s3_bucket" "tfstate" {
  bucket        = var.bucket_name
  force_destroy = var.force_destroy
  tags = { Name = var.bucket_name, Purpose = "tfstate" }
}

resource "aws_s3_bucket_public_access_block" "block" {
  bucket = aws_s3_bucket.tfstate.id
  block_public_acls = true
  block_public_policy = true
  ignore_public_acls = true
  restrict_public_buckets = true
}

resource "aws_dynamodb_table" "tflock" {
  name         = var.dynamodb_table
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"
  attribute {
	name = "LockID"
	type = "S"
  }

  tags = {
	Name = var.dynamodb_table
	Purpose = "tflock"
  }
}

output "bucket_name"   { value = aws_s3_bucket.tfstate.bucket }
output "dynamodb_table"{ value = aws_dynamodb_table.tflock.name }
output "region"        { value = var.region }
