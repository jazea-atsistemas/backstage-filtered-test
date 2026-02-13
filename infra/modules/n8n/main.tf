locals {
  dns_name = "n8n.${var.zone_name}"
}

resource "aws_acm_certificate" "n8n" {
  domain_name       = local.dns_name
  validation_method = "DNS"
}

locals {
  validation = tolist(aws_acm_certificate.n8n.domain_validation_options)[0]
}

resource "aws_route53_record" "n8n_validation" {
  zone_id = var.zone_id
  name    = local.validation.resource_record_name
  type    = local.validation.resource_record_type
  records = [local.validation.resource_record_value]
  ttl     = 60
}

resource "aws_acm_certificate_validation" "n8n" {
  certificate_arn         = aws_acm_certificate.n8n.arn
  validation_record_fqdns = [aws_route53_record.n8n_validation.fqdn]
}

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
resource "helm_release" "n8n" {
  name       = "n8n"
#  repository = ""
  chart      = "oci://8gears.container-registry.com/library/n8n"
  namespace  = kubernetes_namespace_v1.n8n.metadata[0].name

  create_namespace = false

  values = [yamlencode({
    image = {
      tag = "2.8.2"
    }
    main = {
      persistence = {
        enabled       = true
        type	    = "existing"
        existingClaim = kubernetes_persistent_volume_claim_v1.n8n.metadata[0].name
      }
    }
    ingress = {
      enabled = true
      annotations = {
        "kubernetes.io/ingress.class"               = "alb"
        "alb.ingress.kubernetes.io/scheme"          = "internet-facing"
        "alb.ingress.kubernetes.io/ssl-redirect"    = "443"
        "alb.ingress.kubernetes.io/certificate-arn" = aws_acm_certificate.n8n.arn
        "alb.ingress.kubernetes.io/target-type"     = "ip"
        "external-dns.alpha.kubernetes.io/hostname" = local.dns_name
      }
      hosts = [
        {
          host = local.dns_name
          paths = [
            {
              path     = "/"
              pathType = "Prefix"
            }
          ]
        }
      ]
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
