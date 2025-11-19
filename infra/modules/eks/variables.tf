variable "project"      { type = string }
variable "environment"  { type = string }
variable "region"       { type = string }

variable "vpc_id"          { type = string }
variable "private_subnets" { type = list(string) }

variable "k8s_version"      { type = string }
variable "node_instance_type" { type = string }
variable "node_min"         { type = number }
variable "node_max"         { type = number }
variable "node_desired"     { type = number }
variable "capacity_type"    { type = string }