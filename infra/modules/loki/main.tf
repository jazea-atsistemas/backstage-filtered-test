# PVC for Loki
resource "kubernetes_persistent_volume_claim_v1" "loki" {
  metadata {
    name      = "loki"
    namespace = var.namespace
  }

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

# Helm Release for Loki (Single Binary mode for MVP)
resource "helm_release" "loki" {
  name       = "loki"
  repository = "https://grafana.github.io/helm-charts"
  chart      = "loki"
  namespace  = var.namespace

  values = [yamlencode({
    loki = {
      auth_enabled = false
      commonConfig = {
        replication_factor = 1
      }
      storage = {
        type = "filesystem"
      }
    }
    singleBinary = {
      replicas = 1
      persistence = {
        enabled       = true
        existingClaim = kubernetes_persistent_volume_claim_v1.loki.metadata[0].name
      }
    }
    gateway = {
      enabled = false
    }
    test = {
      enabled = false
    }
  })]
}
