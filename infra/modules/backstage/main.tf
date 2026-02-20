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

resource "kubernetes_service_account" "backstage" {
  metadata {
    name      = "backstage"
    namespace = "backstage"
  }
}

resource "kubernetes_cluster_role" "backstage_read" {
  metadata {
    name = "backstage-read"
  }

  # Core API
  rule {
    api_groups = [""]
    resources = [
      "pods",
      "services",
      "endpoints",
      "configmaps",
      "secrets",
      "events",
      "namespaces",
      "nodes",
      "resourcequotas",
      "limitranges",
    ]
    verbs = ["get", "list", "watch"]
  }

  # Pod logs (subresource)
  rule {
    api_groups = [""]
    resources  = ["pods/log"]
    verbs      = ["get"]
  }

  # Pod deletion (destructive)
  rule {
    api_groups = [""]
    resources  = ["pods"]
    verbs      = ["delete"]
  }

  # Apps API
  rule {
    api_groups = ["apps"]
    resources = [
      "deployments",
      "replicasets",
      "statefulsets",
      "daemonsets",
    ]
    verbs = ["get", "list", "watch"]
  }

  # Batch API
  rule {
    api_groups = ["batch"]
    resources = [
      "jobs",
      "cronjobs",
    ]
    verbs = ["get", "list", "watch"]
  }

  # Autoscaling API
  rule {
    api_groups = ["autoscaling"]
    resources  = ["horizontalpodautoscalers"]
    verbs      = ["get", "list", "watch"]
  }

  # Networking API
  rule {
    api_groups = ["networking.k8s.io"]
    resources  = ["ingresses"]
    verbs      = ["get", "list", "watch"]
  }

  # Metrics API
  rule {
    api_groups = ["metrics.k8s.io"]
    resources  = ["pods", "nodes"]
    verbs      = ["get", "list"]
  }
}

resource "kubernetes_cluster_role_binding" "backstage_read" {
  metadata {
    name = "backstage-read"
  }

  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account.backstage.metadata[0].name
    namespace = kubernetes_service_account.backstage.metadata[0].namespace
  }

  role_ref {
    kind      = "ClusterRole"
    name      = kubernetes_cluster_role.backstage_read.metadata[0].name
    api_group = "rbac.authorization.k8s.io"
  }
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
        image = {
          registry = "ghcr.io"
          repository = "knowmad-mood/backstage/pgsql-vector"
          tag = "latest"
          pullSecrets = ["imagepullsecret"]
        }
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
      serviceAccount = {
        create = false
        name   = kubernetes_service_account.backstage.metadata[0].name
      }
    }
  )]
}
