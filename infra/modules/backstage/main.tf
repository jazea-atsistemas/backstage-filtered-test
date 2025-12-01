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
            password = "<password>"
            database = "backstage"
          }
        }
      }
    }
    service = {
      type = "NodePort"
      port = 80
      targetPort = 7007
    }
  })]
}
