output "vpc_id" {
  description = "ID of the provisioned VPC"
  value       = module.vpc.vpc_id
}

output "public_subnets" {
  description = "List of the VPC's public subnets"
  value       = module.vpc.public_subnets
}

output "database_subnets" {
  description = "List of the VPC's database subnets"
  value       = module.vpc.database_subnets
}

output "private_subnets" {
  description = "List of the VPC's private subnets"
  value       = module.vpc.private_subnets
}

output "dns_hosted_zone_public_name" {
  description = "Name of the default public hosted zone"
  value       = module.dns_zone.zone_name
}

output "dns_hosted_zone_public_id" {
  description = "ID of the default public hosted zone"
  value       = module.dns_zone.zone_id
}

output "dns_hosted_zone_public_name_servers" {
  description = "A list of name servers associated with the default public hosted zone"
  value       = module.dns_zone.name_servers
}

output "acm_arn" {
  description = "The ARN of the certificate"
  value       = module.acm.arn
}
