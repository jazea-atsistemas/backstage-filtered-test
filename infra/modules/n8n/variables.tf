variable "region"                             { type = string }
variable "cluster_name"                       { type = string }
variable "cluster_endpoint"                   { type = string }
variable "cluster_certificate_authority_data" { type = string }
variable "cluster_auth_token"                 { type = string }

variable "namespace" {
  type    = string
  default = "n8n"
}

variable "storage_size" {
  type    = string
  default = "10Gi"
}

variable "zone_id" {
  type = string
}

variable "zone_name" {
  type = string
}
