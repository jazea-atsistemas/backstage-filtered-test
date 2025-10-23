variable "bucket_name" {
	type = string
}

variable "dynamodb_table" {
	type = string
}

variable "region" {
	type = string
	default = "eu-west-1"
}

variable "force_destroy" {
	type = bool
	default = false
}
