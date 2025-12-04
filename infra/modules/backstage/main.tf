locals {
  dns_name = "backstage.${var.zone_name}"
}

resource "aws_acm_certificate" "backstage" {
  domain_name       = local.dns_name
  validation_method = "DNS"
}

locals {
  validation = tolist(aws_acm_certificate.backstage.domain_validation_options)[0]

}

data "aws_ssm_parameter" "pull_secret" {
  name = "/knowmadmood/backstage/github_token"
}

resource "kubernetes_secret" "pull_secret" {
  metadata {
    name      = "imagepullsecret"
    namespace = "backstage"
  }

  data = {
    ".dockerconfigjson" = data.aws_ssm_parameter.pull_secret.value
  }

  type = "kubernetes.io/dockerconfigjson"
}

resource "aws_route53_record" "backstage_validation" {
  zone_id = var.zone_id
  name    = local.validation.resource_record_name
  type    = local.validation.resource_record_type
  records = [local.validation.resource_record_value]
  ttl     = 60
}

resource "aws_acm_certificate_validation" "backstage" {
  certificate_arn         = aws_acm_certificate.backstage.arn
  validation_record_fqdns = [aws_route53_record.backstage_validation.fqdn]
}


resource "helm_release" "backstage" {
  name             = "backstage"
  repository       = "https://backstage.github.io/charts"
  chart            = "backstage"
  namespace        = "backstage"
  create_namespace = true
  values = [yamlencode(
    {
      ingress = {
        enabled = true
        annotations = {
          "kubernetes.io/ingress.class"               = "alb"
          "alb.ingress.kubernetes.io/scheme"          = "internet-facing"
          "alb.ingress.kubernetes.io/ssl-redirect"    = "443"
          "alb.ingress.kubernetes.io/certificate-arn" = aws_acm_certificate.backstage.arn
          "alb.ingress.kubernetes.io/target-type"     = "ip"
          "external-dns.alpha.kubernetes.io/hostname" = local.dns_name
        }
        host = local.dns_name
      }
      postgresql = {
        enabled = true
        auth = {
          secretKeys = {
            adminPasswordKey = SECRET-WAS-HERE
            userPasswordKey  = SECRET-WAS-HERE
          }
        }
      }
      backstage = {
        image = {
          registry    = "ghcr.io"
          repository  = "knowmad-mood/backstage/backstage"
          tag         = "latest"
          pullSecrets = ["imagepullsecret"]
        }
        appConfig = jsondecode(var.app_config)
      }
    }
  )]
}
