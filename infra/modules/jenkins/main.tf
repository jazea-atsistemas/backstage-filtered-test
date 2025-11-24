terraform {
  required_version = ">= 1.3"

  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.38"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.13"
    }
  }
}

provider "kubernetes" {
  host                   = var.cluster_endpoint
  cluster_ca_certificate = base64decode(var.cluster_certificate_authority_data)
  token                  = var.cluster_auth_token
}

provider "helm" {
  kubernetes {
    host                   = var.cluster_endpoint
    cluster_ca_certificate = base64decode(var.cluster_certificate_authority_data)
    token                  = var.cluster_auth_token
  }
}

# Namespace for Jenkins
resource "kubernetes_namespace_v1" "jenkins" {
  metadata {
    name = var.namespace
  }
}

# Jenkins chart (PVC managed by the Helm chart itself)
resource "helm_release" "jenkins" {
  name       = "jenkins"
  repository = "https://charts.jenkins.io"
  chart      = "jenkins"
  namespace  = kubernetes_namespace_v1.jenkins.metadata[0].name

  # Namespace is created by the kubernetes provider, not Helm
  create_namespace = false

  # Ensure namespace exists before installing the chart
  depends_on = [
    kubernetes_namespace_v1.jenkins
  ]

  values = [
    yamlencode({
      controller = {
        adminUser     = var.admin_user
        adminPassword = var.admin_password

        # Let the chart create and manage the PVC
        persistence = {
          enabled      = true
          storageClass = "gp3"
          size         = var.storage_size  # e.g. "50Gi"
        }

        ingress = {
          enabled = false
          # To expose Jenkins via ALB in the future:
          # enabled = true
          # hostName = "jenkins-dev.example.com"
          # annotations = {
          #   "kubernetes.io/ingress.class"              = "alb"
          #   "alb.ingress.kubernetes.io/scheme"        = "internet-facing"
          #   "alb.ingress.kubernetes.io/target-type"   = "ip"
          # }
        }

        resources = {
          requests = {
            cpu    = "500m"
            memory = "1Gi"
          }
          limits = {
            cpu    = "1"
            memory = "2Gi"
          }
        }
      }
    })
  ]
}