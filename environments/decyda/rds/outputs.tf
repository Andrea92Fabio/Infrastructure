output "rds_endpoint" {
  description = "RDS instance endpoint"
  value       = module.rds.endpoint
}

output "rds_address" {
  description = "RDS instance address"
  value       = module.rds.address
}

output "rds_port" {
  description = "RDS instance port"
  value       = module.rds.port
}

output "database_name" {
  description = "Database name"
  value       = module.rds.database_name
}

output "security_group_id" {
  description = "RDS security group ID"
  value       = module.rds.security_group_id
}

output "secrets_manager_secret_arn" {
  description = "Secrets Manager secret ARN containing connection details"
  value       = module.rds.secrets_manager_secret_arn
  sensitive   = true
}
