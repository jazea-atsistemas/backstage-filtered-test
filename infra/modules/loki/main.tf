# Helm Release for Loki (Single Binary mode for MVP)
resource "helm_release" "loki" {
  name       = "loki"
  repository = "https://grafana.github.io/helm-charts"
  chart      = "loki"
  namespace  = var.namespace

  values = [yamlencode({
    deploymentMode = "singleBinary"

    loki = {
      auth_enabled = false
      commonConfig = {
        replication_factor = 1
      }
      storage = {
        type = "filesystem"
      }

      schemaConfig = {
        configs = [
          {
            from         = "2024-01-01"
            store        = "tsdb"
            object_store = "filesystem"
            schema       = "v13"
            index = {
              prefix = "loki_index_"
              period = "24h"
            }
          }
        ]
      }
    }

    singleBinary = {
      replicas = 1
      persistence = {
        enabled       = true
      }
      resources = {
        requests = {
          cpu    = "100m"
          memory = "512Mi"
        }
        limits = {
          cpu    = "500m"
          memory = "1Gi"
        }
      }
      resources = {
        limits = {
          cpu    = "500m"
          memory = "1.5Gi"
        }
        requests = {
          cpu    = "100m"
          memory = "512Mi"
        }
      }
    }

    # Explicitly disable scalable targets
    backend = { replicas = 0 }
    read    = { replicas = 0 }
    write   = { replicas = 0 }

    chunksCache = { enabled = false }
    resultsCache = { enabled = false }

    gateway = {
      enabled = false
    }
    test = {
      enabled = false
    }
  })]
}
