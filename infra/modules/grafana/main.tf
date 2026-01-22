locals {
  dns_name = "grafana.${var.zone_name}"
}

resource "aws_acm_certificate" "grafana" {
  domain_name       = local.dns_name
  validation_method = "DNS"
}

locals {
  validation = tolist(aws_acm_certificate.grafana.domain_validation_options)[0]
}

resource "aws_route53_record" "grafana_validation" {
  zone_id = var.zone_id
  name    = local.validation.resource_record_name
  type    = local.validation.resource_record_type
  records = [local.validation.resource_record_value]
  ttl     = 60
}

resource "aws_acm_certificate_validation" "grafana" {
  certificate_arn         = aws_acm_certificate.grafana.arn
  validation_record_fqdns = [aws_route53_record.grafana_validation.fqdn]
}

locals {
  dashboard_files = fileset("${path.module}/../../dashboards", "*.json")
}

resource "kubernetes_config_map" "dashboards" {
  for_each = local.dashboard_files

  metadata {
    name      = "grafana-dashboard-${replace(each.value, ".json", "")}"
    namespace = var.namespace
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
  namespace  = var.namespace

  values = [yamlencode({
    persistence = {
      enabled       = true
    }
    adminPassword = var.admin_password
    ingress = {
      enabled = true
      annotations = {
        "kubernetes.io/ingress.class"           = "alb"
        "alb.ingress.kubernetes.io/scheme"      = "internet-facing"
        "alb.ingress.kubernetes.io/ssl-redirect"    = "443"
        "alb.ingress.kubernetes.io/certificate-arn" = aws_acm_certificate.grafana.arn
        "alb.ingress.kubernetes.io/target-type"     = "ip"
        "external-dns.alpha.kubernetes.io/hostname" = local.dns_name
      }
      hosts = [ local.dns_name ]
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
