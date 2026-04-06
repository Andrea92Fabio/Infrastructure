output "database_subnet_ids" {
  description = "Database subnet IDs"
  value       = module.vpc.database_subnets
}
