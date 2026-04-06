output "cluster_name" {
  value       = aws_eks_cluster.this.name
  description = "EKS cluster name"
}

output "arn" {
  value       = aws_eks_cluster.this.arn
  description = "EKS cluster ARN"
}

output "endpoint" {
  value       = aws_eks_cluster.this.endpoint
  description = "EKS API server endpoint"
}

output "certificate_authority_data" {
  value       = try(aws_eks_cluster.this.certificate_authority[0].data, null)
  description = "Cluster CA (base64)"
}

output "nodegroup_name" {
  value       = aws_eks_node_group.this.node_group_name
  description = "Managed nodegroup name"
}

output "launch_template_id" {
  value       = aws_launch_template.ng_lt.id
  description = "Launch template ID for the nodegroup"
}

# KMS (keys are created in-module; return null when disabled)
output "envelope_kms_key_arn" {
  value       = try(module.envelope_kms[0].key_arn, null)
  description = "CMK ARN used for envelope encryption (null if disabled)"
}

output "ebs_kms_key_arn" {
  value       = try(module.ebs_kms[0].key_arn, null)
  description = "CMK ARN used for EBS encryption (null if AWS-managed key is used)"
}

output "cluster_endpoint" {
  value       = aws_eks_cluster.this.endpoint
  description = "(Alias) EKS API server endpoint"
}

# OIDC provider ARN (used by IAM roles for service accounts)
output "oidc_provider_arn" {
  value       = aws_iam_openid_connect_provider.eks.arn
  description = "ARN of the OIDC provider associated with the EKS cluster"
}

# OIDC provider URL (for IAM roles that integrate with Kubernetes service accounts)
output "oidc_id" {
  value       = data.aws_eks_cluster.this.identity[0].oidc[0].issuer
  description = "OIDC provider URL for the EKS cluster"
}

