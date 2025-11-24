terraform {
  required_version = ">= 1.3"

  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.38"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.1.1"
    }
  }
}

provider "kubernetes" {
  host                   = var.cluster_endpoint
  cluster_ca_certificate = base64decode(var.cluster_certificate_authority_data)
  token                  = var.cluster_auth_token
}

provider "helm" {
  kubernetes = {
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

# PVC para Jenkins (usa la StorageClass gp3 que ya creas en addons)
resource "kubernetes_persistent_volume_claim_v1" "jenkins" {
  metadata {
    name      = "jenkins"
    namespace = var.namespace
    annotations = {
         "meta.helm.sh/release-name"      = "jenkins"
         "meta.helm.sh/release-namespace" = "jenkins"
    }
    labels = {
         "app.kubernetes.io/managed-by" = "Helm"
    }
  }

  wait_until_bound = false

  spec {
    access_modes = ["ReadWriteOnce"]

    resources {
      requests = {
        storage = var.storage_size
      }
    }

    storage_class_name = "gp3"
  }
}

# Chart oficial de Jenkins
resource "helm_release" "jenkins" {
  name       = "jenkins"
  repository = "https://charts.jenkins.io"
  chart      = "jenkins"
  namespace  = kubernetes_namespace_v1.jenkins.metadata[0].name

  # Namespace is created by the kubernetes provider, not Helm
  create_namespace = false

  values = [yamlencode({
    # PVC pre-creado
    persistence = {
      enabled          = true
      existingClaim    = kubernetes_persistent_volume_claim_v1.jenkins.metadata[0].name
    }
    controller = {
      admin = {
          username = var.admin_user
          password = var.admin_password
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
