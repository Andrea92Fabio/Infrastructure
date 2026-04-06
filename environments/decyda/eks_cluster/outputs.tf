output "cluster_name" {
  value       = module.eks.cluster_name # alias exposed by module
  description = "EKS cluster name"
}

output "cluster_endpoint" {
  value       = module.eks.cluster_endpoint # alias exposed by module
  description = "EKS API server endpoint"
}

output "envelope_kms_key_arn" {
  value       = module.eks.envelope_kms_key_arn # null if disabled
  description = "Envelope CMK ARN (null when disabled)"
}

output "ebs_kms_key_arn" {
  value       = module.eks.ebs_kms_key_arn # null if disabled
  description = "EBS CMK ARN (null when disabled; AWS-managed used otherwise)"
}
