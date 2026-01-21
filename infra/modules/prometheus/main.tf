resource "kubernetes_namespace_v1" "monitoring" {
  metadata {
    name = var.namespace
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
        enabled = true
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
