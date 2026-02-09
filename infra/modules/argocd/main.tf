locals {
  dns_name = "argocd.${var.zone_name}"
}

resource "aws_acm_certificate" "argocd" {
  domain_name       = local.dns_name
  validation_method = "DNS"
}

locals {
  validation = tolist(aws_acm_certificate.argocd.domain_validation_options)[0]

}

data "aws_ssm_parameter" "repo_secret" {
  name = "/knowmadmood/backstage/argocd/github_token"
}

resource "kubernetes_namespace" "argocd" {
  metadata {
    name = "argocd"
  }
}

#resource "kubernetes_secret" "repo_secret" {
#  metadata {
#    name      = "reposecret"
#    namespace = "argocd"
#    labels = {
#      app = "argocd"
#      "argocd.argoproj.io/secret-type" = "repository"
#    }
#  }
#
#  data = {
#    type     = "git"
#    url	     = "https://github.com/knowmad-mood/backstage-argocd-states.git"
#    username = "x-access-token"
#    password = data.aws_ssm_parameter.repo_secret.value
#  }
#}

resource "aws_route53_record" "argocd_validation" {
  zone_id = var.zone_id
  name    = local.validation.resource_record_name
  type    = local.validation.resource_record_type
  records = [local.validation.resource_record_value]
  ttl     = 60
}

resource "aws_acm_certificate_validation" "argocd" {
  certificate_arn         = aws_acm_certificate.argocd.arn
  validation_record_fqdns = [aws_route53_record.argocd_validation.fqdn]
}

resource "kubernetes_service_account" "argocd" {
  metadata {
    name      = "argocd"
    namespace = "argocd"
  }
}

resource "kubernetes_cluster_role" "argocd_read" {
  metadata {
    name = "argocd-read"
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

resource "kubernetes_cluster_role_binding" "argocd_read" {
  metadata {
    name = "argocd-read"
  }

  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account.argocd.metadata[0].name
    namespace = kubernetes_service_account.argocd.metadata[0].namespace
  }

  role_ref {
    kind      = "ClusterRole"
    name      = kubernetes_cluster_role.argocd_read.metadata[0].name
    api_group = "rbac.authorization.k8s.io"
  }
}

resource "random_password" "argocd_secret" {
  length           = 16
  special          = true
  upper            = true
  lower            = true
  number           = true
}

resource "helm_release" "argocd" {
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  namespace        = "argocd"
  create_namespace = true
  values = [yamlencode(
    {
      "configs" = {
	"secret" = {
	  "server" = { "secretkey" = random_password.argocd_secret.result }
        }
        "credentialTemplates" = {
          "https-creds" = {
            "url"      = "https://github.com/knowmad-mood"
            "username" = "x-access-token"
            SECRET-WAS-HERE = data.aws_ssm_parameter.repo_secret.value
          }
	}
        "repositories" = {
          "knowmadmood-backstage-org" = {
            "url"  = "https://github.com/knowmad-mood/backstage-argocd-states"
            "name" = "backstage-projects"
          }
        }
      },
     "server" = {
        "serviceAccount" = {
          "create" = false,
          "name"   = kubernetes_service_account.argocd.metadata[0].name
        },
        "ingress" = {
          "enabled" = true,
          "hostname" = local.dns_name,
          annotations = {
            "kubernetes.io/ingress.class"               = "alb"
            "alb.ingress.kubernetes.io/scheme"          = "internet-facing"
            "alb.ingress.kubernetes.io/ssl-redirect"    = "443"
            "alb.ingress.kubernetes.io/certificate-arn" = aws_acm_certificate.argocd.arn
            "alb.ingress.kubernetes.io/target-type"     = "ip"
            "external-dns.alpha.kubernetes.io/hostname" = local.dns_name
          }
        },
        "extraArgs" = [
          "--insecure"
        ]
      },
      "controller" = {
        "serviceAccount" = {
          "create" = false,
          "name"   = kubernetes_service_account.argocd.metadata[0].name
        }
      },
      "repoServer" = {
        "serviceAccount" = {
          "create" = false,
          "name"   = kubernetes_service_account.argocd.metadata[0].name
        }
      },
      "applicationSet" = {
        "serviceAccount" = {
          "create" = false,
          "name"   = kubernetes_service_account.argocd.metadata[0].name
        }
      }
    }		
  )]
}
