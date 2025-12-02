locals {
  oidc_provider_hostpath = replace(
    element(split("oidc-provider/", var.oidc_provider_arn), 1),
    "https://",
    ""
  )
}


# IAM para EBS CSI
resource "aws_iam_role" "ebs_csi" {
  name = "${var.cluster_name}-ebs-csi-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Federated = var.oidc_provider_arn
      }
      Action = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "${local.oidc_provider_hostpath}:sub" = "system:serviceaccount:kube-system:ebs-csi-controller-sa"
          "${local.oidc_provider_hostpath}:aud" = "sts.amazonaws.com"
        }
      }

    }]
  })
}

resource "aws_iam_role_policy_attachment" "ebs_csi_policy" {
  role       = aws_iam_role.ebs_csi.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
}


# Aquí puedes añadir política gestionada/inline para EBS CSI según tu versión
# ...

resource "aws_eks_addon" "ebs_csi" {
  cluster_name             = var.cluster_name
  addon_name               = "aws-ebs-csi-driver"
  service_account_role_arn = aws_iam_role.ebs_csi.arn
}

resource "kubernetes_storage_class_v1" "gp3" {
  metadata {
    name = "gp3"
    annotations = {
      "storageclass.kubernetes.io/is-default-class" = "true"
    }
  }

  # Nuevo nombre de atributo en provider 2.38
  storage_provisioner   = "ebs.csi.aws.com"
  volume_binding_mode   = "WaitForFirstConsumer"
  reclaim_policy        = "Delete"
  allow_volume_expansion = true

  parameters = {
    type = "gp3"
  }
}
