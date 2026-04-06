output "ecr_pull_images_role_arn" {
  description = "ARN of the IAM role that grants ECR read access"
  value       = aws_iam_role.ecr_pull_images.arn
}


output "ecr_reader_service_account_name" {
  value = kubernetes_service_account.ecr_reader.metadata[0].name
}


output "ecr_reader_namespace" {
  value = kubernetes_service_account.ecr_reader.metadata[0].namespace
}
