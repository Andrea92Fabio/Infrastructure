provider "aws" {
  region = var.region
}
data "aws_caller_identity" "current" {}
module "kms" {
  source          = "../../../aws/modules/kms-key"
  description     = "Decyda ${var.env} CMK for ECR (and reusable by other services)"
  alias           = "${var.project}-${var.env}-ecr"
  root_account_id = data.aws_caller_identity.current.account_id
  multi_region    = false
  # ----------------------------------------------------------------
  # Totally optional but included to explicitly grant ECR service;
  # permission to use this key for encryption/decryption.
  # Prevents potential AccessDenied when ECR pushes images.
  # FYI: If later we want CI/CD or service roles explicitly allowed, kms-key module supports that via policy inputs.
  #----------------------------------------------------------------
  service_grant_conditions = [{
    sid        = "AllowECRToUseKeyGrants"
    principals = ["ecr.amazonaws.com"]
    actions = [
      "kms:CreateGrant",
      "kms:ListGrants",
      "kms:RevokeGrant",
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:DescribeKey"
    ]
    resources = ["*"]
    condition = {
      "Bool" = {
        "kms:GrantIsForAWSResource" = ["true"]
      }
    }
  }]
  tags = merge({
    Project = var.project
    Env     = var.env
  }, var.tags)
}
output "kms_key_arn" {
  value = module.kms.key_arn
}
output "kms_key_alias" {
  value = module.kms.alias
}
