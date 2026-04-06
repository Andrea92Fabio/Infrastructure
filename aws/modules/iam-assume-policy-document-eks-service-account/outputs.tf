output "policy_json" {
  description = "Generated IAM policy document in JSON format"
  value       = var.enabled ? data.aws_iam_policy_document.this[0].json : null
}
