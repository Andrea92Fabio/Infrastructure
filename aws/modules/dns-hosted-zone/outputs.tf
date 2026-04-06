output "zone_name" {
  description = "Name of the hosted zone"
  value       = var.enabled ? local.hosted_zone[0].name : null
}

output "zone_id" {
  description = "ID of the hosted zone"
  value       = var.enabled ? local.hosted_zone[0].zone_id : null
}

output "zone_arn" {
  description = "ARN of the hosted zone"
  value       = var.enabled ? local.hosted_zone[0].arn : null
}

output "name_servers" {
  description = "A list of name servers associated with the hosted zone"
  value       = var.enabled ? local.hosted_zone[0].name_servers : []
}

output "delegation_set_id" {
  description = "ID of the Route53 Delegation Set"
  value       = local.delegation_set_id
}

#output "resource_policy_id" {
# description = "ID of Route53 Query Log policy (if created)"
# value       = local.create_resource_policy ? aws_cloudwatch_log_resource_policy.this[0].id : null
#}
