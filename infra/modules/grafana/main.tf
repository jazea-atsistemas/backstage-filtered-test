resource "kubernetes_namespace_v1" "monitoring" {
  metadata {
    name = var.namespace
  }
}

# PVC for Grafana
resource "kubernetes_persistent_volume_claim_v1" "grafana" {
  metadata {
    name      = "grafana"
    namespace = kubernetes_namespace_v1.monitoring.metadata[0].name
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

locals {
  dashboard_files = fileset("${path.module}/../../dashboards", "*.json")
}

resource "kubernetes_config_map" "dashboards" {
  for_each = local.dashboard_files

  metadata {
    name      = "grafana-dashboard-${replace(each.value, ".json", "")}"
    namespace = kubernetes_namespace_v1.monitoring.metadata[0].name
    labels = {
      grafana_dashboard = "1"
    }
  }

  data = {
    "${each.value}" = file("${path.module}/../../dashboards/${each.value}")
  }
}

# Helm Release for Grafana
resource "helm_release" "grafana" {
  name       = "grafana"
  repository = "https://grafana.github.io/helm-charts"
  chart      = "grafana"
  namespace  = kubernetes_namespace_v1.monitoring.metadata[0].name

  values = [yamlencode({
    persistence = {
      enabled       = true
      existingClaim = kubernetes_persistent_volume_claim_v1.grafana.metadata[0].name
    }
    adminPassword = var.admin_password
    ingress = {
      enabled = true
      annotations = {
        "kubernetes.io/ingress.class"           = "alb"
        "alb.ingress.kubernetes.io/scheme"      = "internet-facing"
        "alb.ingress.kubernetes.io/target-type" = "ip"
      }
      path = "/"
    }
    sidecar = {
      dashboards = {
        enabled = true
        label   = "grafana_dashboard"
        folder  = "/tmp/dashboards"
      }
    }
  })]
}
