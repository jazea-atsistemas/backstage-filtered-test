variable "namespace" {
  description = "Kubernetes namespace"
  type        = string
  default     = "monitoring"
}

variable "storage_size" {
  description = "Storage size for persistence"
  type        = string
  default     = "5Gi"
}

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

variable "region" {
  description = "AWS region"
  type        = string
}
