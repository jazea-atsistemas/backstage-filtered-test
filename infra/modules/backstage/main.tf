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
resource "random_password" "postgres" {
  length  = 18
  special = false
}
resource "helm_release" "postgresql" {
  name       = "backstage-postgresql"
  repository = "https://charts.bitnami.com/bitnami"
  chart      = "postgresql"
  namespace  = "backstage"
  create_namespace = true
  values = [yamlencode({
    auth = {
      username = "backstage"
      password = random_password.postgres.result
      database = "backstage"
    }
    primary = {
      persistence = { enabled = true, size = "20Gi" }
      resources   = {
        requests = { cpu = "500m", memory = "1Gi" }
        limits   = { cpu = "1",    memory = "2Gi" }
      }
    }
  })]
  depends_on = [var.eks_cluster_name]
}
resource "helm_release" "backstage" {
  name       = "backstage"
  repository = "https://backstage.github.io/charts"
  chart      = "backstage"
  namespace  = "backstage"
  create_namespace = true
  values = [yamlencode({
    image = {
      registry   = "ghcr.io"
      repository = "backstage/backstage"
      tag        = "latest"
      pullPolicy = "IfNotPresent"
    }
    replicaCount = 1
    resources = {
      requests = { cpu = "500m", memory = "1500Mi" }
      limits   = { cpu = "1",    memory = "2Gi" }
    }
    appConfig = {
      app = { baseUrl = "https://${var.backstage_host}" }
      backend = {
        baseUrl = "https://${var.backstage_host}"
        database = {
          client = "pg"
          connection = {
            host     = "backstage-postgresql"
            port     = 5432
            user     = "backstage"
            password = random_password.postgres.result
            database = "backstage"
          }
        }
      }
    }
    ingress = {
      enabled    = true
      className  = "alb"
      annotations = {
        "kubernetes.io/ingress.class"               = "alb"
        "alb.ingress.kubernetes.io/scheme"          = "internet-facing"
        "alb.ingress.kubernetes.io/target-type"     = "ip"
        "alb.ingress.kubernetes.io/listen-ports"    = "[{\"HTTP\": 80}]"
      }
      hosts = [{
        host  = var.backstage_host
        paths = [ { path = "/", pathType = "Prefix" } ]
      }]
    }
  })]
  depends_on = [helm_release.postgresql]
}
