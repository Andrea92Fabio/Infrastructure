# https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/query-logs.html

data "aws_iam_policy_document" "this" {
  statement {
    sid = "AllowRoute53QueryLog"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]

    resources = ["arn:aws:logs:*:*:log-group:${var.log_group_prefix}/*"]

    principals {
      identifiers = ["route53.amazonaws.com"]
      type        = "Service"
    }
  }
}
