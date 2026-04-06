# ==================================================================
# Module: AWS ECR Repository (multi-repo, KMS required)
# ==================================================================
locals {
  repo_set = toset(var.repository_names)
  lifecycle_policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Keep last ${var.lifecycle_policy_keep_last} images"
      selection = {
        tagStatus   = "any"
        countType   = "imageCountMoreThan"
        countNumber = var.lifecycle_policy_keep_last
      }
      action = { type = "expire" }
    }]
  })
}
# Resolve KMS by alias if provided. If alias is invalid, this data source errors early.
data "aws_kms_alias" "from_alias" {
  count = var.kms_key_alias == null ? 0 : 1
  name  = var.kms_key_alias
}
locals {
  effective_kms_arn = coalesce(
    try(data.aws_kms_alias.from_alias[0].target_key_arn, null),
    var.kms_key_arn
  )
  common_tags = merge({
    Project   = var.project
    Env       = var.env
    ManagedBy = "Terraform"
  }, var.tags)
}
resource "aws_ecr_repository" "this" {
  for_each             = local.repo_set
  name                 = each.value
  image_tag_mutability = var.image_tag_mutability
  image_scanning_configuration {
    scan_on_push = var.scan_on_push
  }
  # KMS
  encryption_configuration {
    encryption_type = "KMS"
    kms_key         = local.effective_kms_arn
  }
  force_delete = var.force_delete
  tags         = local.common_tags
  lifecycle {
    precondition {
      condition     = (var.kms_key_arn != null && var.kms_key_alias == null) || (var.kms_key_arn == null && var.kms_key_alias != null)
      error_message = "You must specify either kms_key_arn or kms_key_alias (but not both)."
    }
  }
}
resource "aws_ecr_lifecycle_policy" "this" {
  for_each   = aws_ecr_repository.this
  repository = each.value.name
  policy     = local.lifecycle_policy
}
