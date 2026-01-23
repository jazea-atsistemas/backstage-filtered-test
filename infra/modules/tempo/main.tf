resource "helm_release" "tempo" {
  name       = "tempo"
  repository = "https://grafana.github.io/helm-charts"
  chart      = "tempo"
  namespace  = var.namespace

  values = [yamlencode({
    tempo = {
      repository = "grafana/tempo"
      tag        = "latest"
    }

    deploymentMode = "singleBinary"

    # Minimalist configuration for MVP
    storage = {
      trace = {
        backend = "local"
        local = {
          path = "/var/tempo/traces"
        }
        wal = {
          path = "/var/tempo/wal"
        }
      }
    }

    persistence = {
      enabled = true
      size    = var.storage_size
    }

    # Enable OTLP receivers
    tempo = {
      receivers = {
        otlp = {
          protocols = {
            grpc = {
              endpoint = "0.0.0.0:4317"
            }
            http = {
              endpoint = "0.0.0.0:4318"
            }
          }
        }
      }
    }
  })]
}
