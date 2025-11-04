variable "project" {
  description = "Nombre del proyecto (prefijo para recursos)"
  type        = string
  default     = "backstage"
}

variable "environment" {
  description = "Entorno (dev, qa, prod, ...)"
  type        = string
}

variable "region" {
  description = "Región AWS"
  type        = string
  default     = "eu-west-1"
}

variable "vpc_cidr" {
  description = "CIDR de la VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "az_count" {
  description = "Número de zonas de disponibilidad"
  type        = number
  default     = 3
}

variable "k8s_version" {
  description = "Versión de Kubernetes para EKS"
  type        = string
  default     = "1.30"
}

variable "node_instance_type" {
  description = "Tipo de instancia EC2 para los nodos"
  type        = string
  default     = "t3.medium"
}

variable "node_min" {
  description = "Número mínimo de nodos"
  type        = number
  default     = 2
}

variable "node_max" {
  description = "Número máximo de nodos"
  type        = number
  default     = 3
}

variable "node_desired" {
  description = "Número deseado de nodos"
  type        = number
  default     = 2
}

variable "capacity_type" {
  description = "Tipo de capacidad (ON_DEMAND o SPOT)"
  type        = string
  default     = "ON_DEMAND"
}

variable "backstage_host" {
  description = "Dominio o FQDN de acceso público a Backstage"
  type        = string
  default     = "backstage.poc.example.com"
}

variable "admin_roles" {
  description = "Roles IAM con permisos de administración en el cluster"
  type        = list(object({ rolearn = string, username = string, groups = list(string) }))
  default     = []
}

variable "admin_users" {
  description = "Usuarios IAM con permisos de administración en el cluster"
  type        = list(object({ userarn = string, username = string, groups = list(string) }))
  default     = []
}
