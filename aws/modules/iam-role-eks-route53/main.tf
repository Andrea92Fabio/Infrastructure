module "label" {
  source      = "../label"
  enabled     = true # always generate id and tags
  namespace   = var.namespace
  tenant      = var.tenant
  environment = var.environment
  stage       = var.stage
  context     = var.context
  name        = var.name
}

resource "aws_iam_role" "this" {
  count = var.enabled ? 1 : 0

  name                 = module.label.id
  path                 = "/"
  description          = var.description
  permissions_boundary = var.permissions_boundary
  assume_role_policy   = module.assume_policy.policy_json

  tags = module.label.tags
}

resource "aws_iam_role_policy" "this" {
  count = var.enabled ? 1 : 0

  name   = module.label.id
  role   = aws_iam_role.this[0].name
  policy = data.aws_iam_policy_document.this[0].json
}

resource "aws_iam_role_policy" "additional" {
  for_each = var.enabled ? var.additional_inline_policies : {}

  name   = join("-", [module.label.id, each.key])
  role   = aws_iam_role.this[0].name
  policy = each.value
}

resource "aws_iam_role_policy_attachment" "additional" {
  count = var.enabled ? length(var.additional_policy_arns) : 0

  role       = aws_iam_role.this[0].name
  policy_arn = var.additional_policy_arns[count.index]
}
