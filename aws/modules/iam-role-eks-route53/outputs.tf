output "role_base_name" {
  description = "Base name of the created role"
  value       = var.enabled ? module.label.name : ""
}

output "role_name" {
  description = "Full name of the created role"
  value       = var.enabled ? aws_iam_role.this[0].name : ""
}

output "role_unique_id" {
  description = "Unique ID of the created role"
  value       = var.enabled ? aws_iam_role.this[0].unique_id : ""
}

output "role_arn" {
  description = "ARN of the created role"
  value       = var.enabled ? aws_iam_role.this[0].arn : ""
}
