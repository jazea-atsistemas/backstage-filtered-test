variable "region"                             { type = string }
variable "cluster_name"                       { type = string }
variable "cluster_endpoint"                   { type = string }
variable "cluster_certificate_authority_data" { type = string }
variable "cluster_auth_token"                 { type = string }
variable "oidc_provider_arn"                  { type = string }