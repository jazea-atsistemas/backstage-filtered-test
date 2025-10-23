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

output "bucket_name"   { value = aws_s3_bucket.tfstate.bucket }
output "region"        { value = var.region }
