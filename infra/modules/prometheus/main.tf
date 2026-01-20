resource "kubernetes_namespace_v1" "monitoring" {
  metadata {
    name = var.namespace
  }
}

# PVC for Prometheus
resource "kubernetes_persistent_volume_claim_v1" "prometheus" {
  metadata {
    name      = "prometheus-server"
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

# Helm Release for Prometheus
resource "helm_release" "prometheus" {
  name       = "prometheus"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "prometheus"
  namespace  = kubernetes_namespace_v1.monitoring.metadata[0].name

  values = [yamlencode({
    server = {
      persistentVolume = {
        existingClaim = kubernetes_persistent_volume_claim_v1.prometheus.metadata[0].name
      }
    }
    alertmanager = {
      enabled = false
    }
    pushgateway = {
      enabled = false
    }
  })]
}
