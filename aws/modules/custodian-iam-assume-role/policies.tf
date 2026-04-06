data "aws_iam_policy_document" "assume" {
  count = var.enabled ? 1 : 0

  statement {
    sid    = "AllowAssumeRole"
    effect = "Allow"

    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = [var.principal_role_arn]
    }
  }
}

# tfsec:ignore:aws-iam-no-policy-wildcards - False positive, this is a requirement
data "aws_iam_policy_document" "this" {
  # checkov:skip=CKV_AWS_108: False positive: policy allows data exfiltration
  # checkov:skip=CKV_AWS_111: False positive: it needs write access to log without constraints
  # checkov:skip=CKV_AWS_356: False positive, this is a requirement
  count = var.enabled ? 1 : 0

  statement {
    sid    = "AllowLogging"
    effect = "Allow"

    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]

    resources = ["*"]
  }

  statement {
    sid    = "AllowLambdaExecution"
    effect = "Allow"

    actions = ["lambda:*"]

    resources = [
      "arn:aws:lambda:*:${local.current_account_id}:function:custodian-*",
    ]
  }

  statement {
    sid    = "AllowLambdaRead"
    effect = "Allow"

    actions = [
      "lambda:Get*",
      "lambda:List*",
    ]

    resources = ["*"]
  }

  statement {
    sid    = "AllowEvents"
    effect = "Allow"

    actions = ["events:*"]

    resources = [
      "arn:aws:events:*:${local.current_account_id}:rule/custodian-*",
    ]
  }

  statement {
    sid    = "AllowEventsRead"
    effect = "Allow"

    actions = [
      "events:Describe*",
      "events:List*",
    ]

    resources = ["*"]
  }

  statement {
    sid    = "AllowIamList"
    effect = "Allow"

    actions = ["iam:List*"]

    resources = ["*"]
  }

  statement {
    sid    = "AllowEc2Describe"
    effect = "Allow"

    actions = ["ec2:Describe*"]

    resources = ["*"]
  }

  statement {
    sid    = "AllowPassRole"
    effect = "Allow"

    actions = ["iam:PassRole"]

    resources = compact(var.pass_roles)
  }
}
