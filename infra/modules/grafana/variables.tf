variable "cluster_endpoint" {
  description = "EKS cluster endpoint"
  type        = string
}

variable "cluster_certificate_authority_data" {
  description = "EKS cluster CA data"
  type        = string
}

variable "cluster_auth_token" {
  description = "EKS cluster auth token"
  type        = string
}

variable "namespace" {
  description = "Namespace for Grafana"
  type        = string
  default     = "monitoring"
}

variable "storage_size" {
  description = "Storage size for Grafana PVC"
  type        = string
  default     = "5Gi"
}

variable "admin_password" {
  description = "Grafana admin password"
  type        = string
  default     = "admin"
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "eu-west-1"
}

variable "zone_id" {
  description = "Zone ID to create dns entry in"
  type        = string
}

variable "zone_name" {
  description = "Zone name"
  type        = string
}

