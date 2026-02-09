provider "aws" {
  region = var.region
}
provider "kubernetes" {
  host                   = var.eks_endpoint
  cluster_ca_certificate = base64decode(var.eks_ca)
  token                  = var.eks_token
}
provider "helm" {
  kubernetes = {
    host                   = var.eks_endpoint
    cluster_ca_certificate = base64decode(var.eks_ca)
    token                  = var.eks_token
  }
}
