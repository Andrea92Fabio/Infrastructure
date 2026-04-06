locals {
  # Standard data key & encrypt/decrypt actions used for roles
  data_key_actions = [
    "kms:Encrypt",
    "kms:Decrypt",
    "kms:ReEncrypt*",
    "kms:GenerateDataKey*",
    "kms:DescribeKey"
  ]
}

data "aws_iam_policy_document" "kms" {
  # Full admin to the account root
  statement {
    sid       = "RootAccountFullAccess"
    effect    = "Allow"
    actions   = ["kms:*"]
    resources = ["*"]
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${var.root_account_id}:root"]
    }
  }

  # Allow listed IAM roles to use the key for data key & encryption operations
  dynamic "statement" {
    for_each = length(var.role_arns_allowed) > 0 ? [1] : []
    content {
      sid       = "AllowRolesDataKeyUse"
      effect    = "Allow"
      actions   = local.data_key_actions
      resources = ["*"]
      principals {
        type        = "AWS"
        identifiers = var.role_arns_allowed
      }
    }
  }

  # Optional service principals / grant helpers (one statement per item)
  dynamic "statement" {
    for_each = var.service_grant_conditions
    content {
      sid       = statement.value.sid
      effect    = "Allow"
      actions   = statement.value.actions
      resources = statement.value.resources
      principals {
        type        = "Service"
        identifiers = statement.value.principals
      }
      dynamic "condition" {
        for_each = statement.value.condition
        content {
          test     = condition.key
          variable = keys(condition.value)[0]
          values   = condition.value[keys(condition.value)[0]]
        }
      }
    }
  }
}

resource "aws_kms_key" "this" {
  description             = var.description
  policy                  = data.aws_iam_policy_document.kms.json
  enable_key_rotation     = true
  deletion_window_in_days = 30
  multi_region            = var.multi_region
  tags                    = var.tags
}

resource "aws_kms_alias" "this" {
  count         = var.alias == null ? 0 : 1
  name          = "alias/${var.alias}"
  target_key_id = aws_kms_key.this.key_id
}
