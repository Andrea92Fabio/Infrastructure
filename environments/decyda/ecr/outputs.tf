output "repository_urls" {
  description = "Map of repository name => URL"
  value       = module.ecr.repository_urls
}
output "repository_arns" {
  description = "Map of repository name => ARN"
  value       = module.ecr.repository_arns
}
output "module_effective_kms_arn" {
  description = "KMS key ARN actually used by ECR."
  value       = module.ecr.effective_kms_arn
}
