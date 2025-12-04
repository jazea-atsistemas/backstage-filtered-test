variable "project" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, prod, etc)"
  type        = string
}

variable "region" {
  description = "AWS region"
  type        = string
}

variable "backstage_host" {
  description = "DNS host for Backstage"
  type        = string
}

variable "eks_endpoint" {
  description = "EKS cluster endpoint"
  type        = string
}

variable "eks_ca" {
  description = "EKS cluster CA certificate (base64)"
  type        = string
}

variable "eks_token" {
  description = "EKS cluster auth token"
  type        = string
}

variable "zone_id" {
  description = "Zone ID to create dns entry in"
  type        = string
}

variable "zone_name" {
  description = "Zone name"
  type        = string
}

variable "app_config" {
  description = "Backstage app config map"
  type        = string
}
