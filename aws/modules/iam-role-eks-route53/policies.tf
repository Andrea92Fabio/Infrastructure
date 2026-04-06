module "assume_policy" {
  source = "../iam-assume-policy-document-eks-service-account"

  enabled                   = var.enabled
  iam_oidc_provider_arn     = var.iam_oidc_provider_arn
  kubernetes_oidc_provider  = var.kubernetes_oidc_provider
  kubernetes_namespace      = var.kubernetes_namespace
  kubernetes_serviceaccount = var.kubernetes_serviceaccount

  providers = {
    aws = aws
  }
}

data "aws_iam_policy_document" "this" {
  # checkov:skip=CKV_AWS_356: False positive: by design [Ensure no IAM policies documents allow "*" as a statement's resource for restrictable actions]
  count = var.enabled ? 1 : 0

  statement {
    sid    = "Route53UpdateRecords"
    effect = "Allow"

    actions = [
      "route53:ChangeResourceRecordSets"
    ]

    # tfsec:ignore:aws-iam-no-policy-wildcards - False positive, default value
    resources = var.hosted_zone_arns
  }

  statement {
    sid    = "Route53ListRecords"
    effect = "Allow"

    actions = [
      "route53:ListHostedZones",
      "route53:ListResourceRecordSets"
    ]

    # tfsec:ignore:aws-iam-no-policy-wildcards - This is by design
    resources = ["*"]
  }
}
