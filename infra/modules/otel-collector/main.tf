resource "helm_release" "otel_collector" {
  name       = "otel-collector"
  repository = "https://open-telemetry.github.io/opentelemetry-helm-charts"
  chart      = "opentelemetry-collector"
  namespace  = var.namespace

  values = [yamlencode({
    mode = "deployment"
    image = {
      repository = "otel/opentelemetry-collector"
      tag        = "0.144.0"
    }

    command = {
      name = "otelcol"
    }

    config = {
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
      
      processors = {
        batch = {}
      }
      
      exporters = {
        otlp = {
          endpoint = "${var.tempo_endpoint}"
          tls = {
            insecure = true
          }
        }
      }
      
      service = {
        pipelines = {
          traces = {
            receivers = ["otlp"]
            processors = ["batch"]
            exporters  = ["otlp", "debug"]
          }
        }
      }
    }

    # Enable service ports
    ports = {
      otlp = {
        enabled    = true
        containerPort = 4317
        servicePort   = 4317
        protocol      = "TCP"
      }
      otlp-http = {
        enabled    = true
        containerPort = 4318
        servicePort   = 4318
        protocol      = "TCP"
      }
    }
  })]
}
