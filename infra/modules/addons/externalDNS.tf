data "aws_iam_policy_document" "externaldns" {
  statement {
    effect = "Allow"

    actions = [
      "route53:ChangeResourceRecordSets"
    ]

    resources = [
      "arn:aws:route53:::hostedzone/*"
    ]
  }

  statement {
    effect = "Allow"

    actions = [
      "route53:ListHostedZones",
      "route53:ListResourceRecordSets"
    ]

    resources = ["*"]
  }
}

resource "aws_iam_policy" "externaldns" {
  name        = "externaldns-policy"
  description = "Permissions for ExternalDNS"
  policy      = data.aws_iam_policy_document.externaldns.json
}

data "aws_iam_policy_document" "externaldns_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }

    actions = ["sts:AssumeRoleWithWebIdentity"]

    condition {
      test     = "StringEquals"
      variable = "${local.oidc_provider_hostpath}:sub"
      values   = ["system:serviceaccount:external-dns:external-dns"]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.oidc_provider_hostpath}:aud"
      values   = ["sts.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "externaldns" {
  name = "externaldns-irsa"

  assume_role_policy = data.aws_iam_policy_document.externaldns_assume_role.json
}

resource "aws_iam_role_policy_attachment" "externaldns" {
  role       = aws_iam_role.externaldns.name
  policy_arn = aws_iam_policy.externaldns.arn
}


resource "helm_release" "external_dns" {
  name       = "external-dns"
  namespace  = "external-dns"
  repository = "https://kubernetes-sigs.github.io/external-dns/"
  chart      = "external-dns"
  version    = "1.15.0"   # example, pin the version you want

  create_namespace = true

  values = [
    yamlencode({
      provider = "aws"
      registry = "txt"
      txtOwnerId = "external-dns-${var.cluster_name}"

      # Required for AWS
      aws = {
        region = "eu-west-1"
        zoneType = "public"
      }

      # Use IRSA
      serviceAccount = {
        create = true
        name   = "external-dns"
        annotations = {
          "eks.amazonaws.com/role-arn" = aws_iam_role.externaldns.arn
        }
      }

      # Only manage records created via annotations
      policy = "upsert-only"

      # Optional but recommended: limit which domains can be modified
      domainFilters = ["devops-knowmadmood.com"]


      sources = [
        "service",
        "ingress",
      ]
    })
  ]
}
