# Caller/account context used to build ARNs and labels
data "aws_caller_identity" "current" {}

module "label" {
  source      = "../label"
  enabled     = true # always generate id and tags for consistent naming across accounts
  namespace   = var.namespace
  tenant      = var.tenant
  environment = var.environment
  name        = var.name
}

locals {
  # Current AWS account ID (target account where the role will be created)
  current_account_id = data.aws_caller_identity.current.account_id
}

resource "aws_iam_role" "this" {
  count = var.enabled ? 1 : 0

  name                 = module.label.id
  path                 = "/"
  description          = "[CloudCustodian] Cross-account role assumed by central automation (e.g., Azure Pipelines)"
  permissions_boundary = var.permissions_boundary
  assume_role_policy   = data.aws_iam_policy_document.assume[0].json

  tags = module.label.tags
}

resource "aws_iam_role_policy" "this" {
  count = var.enabled ? 1 : 0

  name = module.label.id
  role = aws_iam_role.this[0].name
  # Inline policy grants least-privilege access required by your Custodian policies.
  # Tune statements in data.aws_iam_policy_document.this to your use-cases.
  policy = data.aws_iam_policy_document.this[0].json
}
