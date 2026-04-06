output "target_group_arn" {
  description = "ARN of the ALB target group used for NGINX ingress binding"
  value       = module.alb.target_group_arn
}

output "alb_dns_name" {
  description = "Public DNS name of the ALB"
  value       = module.alb.alb_dns_name
}

output "alb_sg_id" {
  description = "Security Group ID assigned to the ALB"
  value       = module.alb.alb_sg_id
}

# --- Certificate ARN (for HTTPS listener)
# Dynamically resolves whichever source was used
output "certificate_arn_used" {
  description = "The ACM certificate ARN actually attached to the ALB (from remote state, existing ARN, or module)"
  value = coalesce(
    try(local.certificate_arn_from_state, ""),
    try(local.existing_acm_arn, ""),
    try(module.acm[0].arn, "")
  )
}

output "vpc_id" {
  description = "VPC where the ALB is deployed"
  value       = local.vpc_id
}

# for quick lookup
output "tags" {
  description = "Consolidated tags applied to ALB resources"
  value       = local.tags
}
