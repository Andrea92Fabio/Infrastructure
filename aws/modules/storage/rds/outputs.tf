output "endpoint" {
  description = "RDS instance endpoint"
  value       = aws_db_instance.db.endpoint
}

output "address" {
  description = "RDS instance address"
  value       = aws_db_instance.db.address
}

output "port" {
  description = "RDS instance port"
  value       = aws_db_instance.db.port
}

output "database_name" {
  description = "Database name"
  value       = aws_db_instance.db.db_name
}

output "security_group_id" {
  description = "Security group ID"
  value       = aws_security_group.rds_sg.id
}

output "secrets_manager_secret_arn" {
  description = "Secrets Manager secret ARN"
  value       = try(aws_secretsmanager_secret.db_connection[0].arn, null)
}

output "identifier" {
  description = "RDS instance identifier"
  value       = aws_db_instance.db.identifier
}

output "kms_principal" {
  value = var.kms_additional_principal_arn
}

