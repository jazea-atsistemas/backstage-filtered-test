variable "namespace" {
  description = "Kubernetes namespace"
  type        = string
  default     = "monitoring"
}

variable "tempo_endpoint" {
  description = "Endpoint of the Tempo OTLP receiver (e.g., tempo.monitoring.svc.cluster.local:4317)"
  type        = string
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
