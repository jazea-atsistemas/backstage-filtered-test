# Namespace for n8n
resource "kubernetes_namespace_v1" "n8n" {
  metadata {
    name = var.namespace
  }
}

# PVC for n8n
resource "kubernetes_persistent_volume_claim_v1" "n8n" {
  metadata {
    name      = "n8n-pvc"
    namespace = var.namespace
    annotations = {
         "meta.helm.sh/release-name"      = "n8n"
         "meta.helm.sh/release-namespace" = var.namespace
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

# Helm Release for n8n
# Using 8gears OCI registry as found in search
resource "helm_release" "n8n" {
  name       = "n8n"
  repository = "oci://8gears.container-registry.com/library"
  chart      = "n8n"
  namespace  = kubernetes_namespace_v1.n8n.metadata[0].name

  create_namespace = false

  values = [yamlencode({
    persistence = {
      enabled       = true
      existingClaim = kubernetes_persistent_volume_claim_v1.n8n.metadata[0].name
    }
    resources = {
      requests = {
        cpu    = "250m"
        memory = "512Mi"
      }
      limits = {
        cpu    = "500m"
        memory = "1Gi"
      }
    }
  })]
}
