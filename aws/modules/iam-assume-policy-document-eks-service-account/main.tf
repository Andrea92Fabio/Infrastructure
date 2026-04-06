data "aws_iam_policy_document" "this" {
  count = var.enabled ? 1 : 0

  statement {
    sid    = "AllowAssumeRole"
    effect = "Allow"

    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type = "Federated"

      identifiers = [
        var.iam_oidc_provider_arn,
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.kubernetes_oidc_provider}:aud"

      values = [
        "sts.amazonaws.com"
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.kubernetes_oidc_provider}:sub"

      values = [
        "system:serviceaccount:${var.kubernetes_namespace}:${var.kubernetes_serviceaccount}"
      ]
    }
  }
}
