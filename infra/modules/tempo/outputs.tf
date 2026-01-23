output "tempo_otlp_grpc_endpoint" {
  description = "Tempo OTLP gRPC endpoint within the cluster"
  value       = "tempo.${var.namespace}.svc.cluster.local:4317"
}
