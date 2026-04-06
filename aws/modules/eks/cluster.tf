#############################################
# IAM role for the EKS cluster (in-module)  #
#############################################

data "aws_iam_policy_document" "eks_cluster_trust" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["eks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "eks_cluster" {
  name               = "${var.cluster_name}-cluster-role"
  assume_role_policy = data.aws_iam_policy_document.eks_cluster_trust.json
  tags               = var.tags
}

resource "aws_iam_role_policy_attachment" "cluster_AmazonEKSClusterPolicy" {
  role       = aws_iam_role.eks_cluster.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

# Attach AmazonEKSVPCResourceController to the cluster role (required for some VPC controller actions)
resource "aws_iam_role_policy_attachment" "eks_cluster_AmazonEKSVPCResourceController" {
  role       = aws_iam_role.eks_cluster.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSVPCResourceController"
}


####################################################
# EKS cluster —
####################################################

resource "aws_eks_cluster" "this" {
  name                          = var.cluster_name
  role_arn                      = aws_iam_role.eks_cluster.arn
  version                       = var.cluster_version
  bootstrap_self_managed_addons = var.bootstrap_self_managed_addons

  vpc_config {
    subnet_ids              = var.private_subnet_ids
    endpoint_private_access = true
    endpoint_public_access  = true
  }

  access_config {
    authentication_mode                         = "API"
    bootstrap_cluster_creator_admin_permissions = true
  }

  dynamic "encryption_config" {
    for_each = var.enable_envelope_kms ? [1] : []
    content {
      provider {
        key_arn = module.envelope_kms[0].key_arn
      }
      resources = ["secrets"]
    }
  }

  tags = var.tags


  lifecycle {
    ignore_changes = [access_config]
  }

  depends_on = [module.envelope_kms]
}

data "aws_eks_cluster" "this" {
  name = var.cluster_name
}

data "tls_certificate" "eks" {
  url = data.aws_eks_cluster.this.identity[0].oidc[0].issuer
}

# Create (register) the OIDC provider in IAM
resource "aws_iam_openid_connect_provider" "eks" {
  url = data.aws_eks_cluster.this.identity[0].oidc[0].issuer

  client_id_list = [
    "sts.amazonaws.com"
  ]

  thumbprint_list = [
    data.tls_certificate.eks.certificates[0].sha1_fingerprint
  ]
}

# Provision a role for external-dns for managing Route53
module "iam_role_eks_route53" {
  source                    = "../iam-role-eks-route53"
  kubernetes_oidc_provider  = aws_iam_openid_connect_provider.eks.url
  iam_oidc_provider_arn     = aws_iam_openid_connect_provider.eks.arn
  kubernetes_namespace      = "external-dns"
  kubernetes_serviceaccount = "external-dns"

  providers = {
    aws = aws
  }

}
