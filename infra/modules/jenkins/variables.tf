variable "region"                             { type = string }
variable "cluster_name"                       { type = string }
variable "cluster_endpoint"                   { type = string }
variable "cluster_certificate_authority_data" { type = string }
variable "cluster_auth_token"                 { type = string }

variable "namespace" {
  type    = string
  default = "jenkins"
}

variable "storage_size" {
  type    = string
  default = "50Gi"
}

variable "admin_user" {
  type    = string
  default = "admin"
}

variable "admin_password" {
  type      = string
  sensitive = true
}