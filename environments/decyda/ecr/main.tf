provider "aws" {
  region = var.region
}
# -------------------------------------------------------------------
# Optionally read KMS ARN from remote state (local testing only)
# -------------------------------------------------------------------
locals {
  use_remote_kms = var.kms_key_arn == null || var.kms_key_arn == ""
}
data "terraform_remote_state" "kms" {
  count   = local.use_remote_kms ? 1 : 0
  backend = "s3"
  config = {
    bucket = "decyda-networking-dev-terraform-state"
    key    = "kms.tfstate"
    region = "eu-south-1"
  }
}
# Use the remote state's KMS key if no kms_key_arn was provided
locals {
  effective_kms_key_arn = local.use_remote_kms ? data.terraform_remote_state.kms[0].outputs.kms_key_arn : var.kms_key_arn
}
module "ecr" {
  source           = "../../../aws/modules/ecr"
  project          = var.project
  env              = var.env
  repository_names = var.repository_names
  # Use either injected KMS key (pipeline) or remote-state fallback (local)
  kms_key_arn                = local.effective_kms_key_arn
  image_tag_mutability       = var.image_tag_mutability
  scan_on_push               = var.scan_on_push
  lifecycle_policy_keep_last = var.lifecycle_policy_keep_last
  force_delete               = var.force_delete
  tags = merge({
    Project   = var.project
    Env       = var.env
    ManagedBy = "Terraform"
  }, var.extra_tags)
}
