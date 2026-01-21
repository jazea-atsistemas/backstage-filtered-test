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
  description = "Namespace for Prometheus"
  type        = string
  default     = "monitoring"
}

variable "storage_size" {
  description = "Storage size for Prometheus PVC"
  type        = string
  default     = "10Gi"
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "eu-west-1"
}
