# -------- Envelope KMS (optional) --------
module "envelope_kms" {
  source = "../kms-key"
  count  = var.enable_envelope_kms ? 1 : 0

  description     = "EKS secrets envelope key"
  root_account_id = data.aws_caller_identity.current.account_id
  multi_region    = false

  # Let the cluster role use this key
  role_arns_allowed = [aws_iam_role.eks_cluster.arn]

  # Allow EKS service to manage grants for cluster-integrated use
  service_grant_conditions = [
    {
      sid        = "AllowEksToUseKeyGrants"
      principals = ["eks.amazonaws.com", "ebs.amazonaws.com", "autoscaling.amazonaws.com"]
      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey",
        "kms:CreateGrant",
        "kms:ListGrants",
        "kms:RevokeGrant"
      ]
      resources = ["*"]
      condition = { "Bool" = { "kms:GrantIsForAWSResource" = ["true"] } }
    }
  ]

  tags = var.tags
}

# -------- EBS KMS (optional; default to AWS-managed when disabled) --------
module "ebs_kms" {
  source = "../kms-key"
  count  = var.enable_custom_ebs_kms ? 1 : 0

  description     = "EKS EBS encryption key"
  root_account_id = data.aws_caller_identity.current.account_id
  multi_region    = false

  # Nodes use the volumes → allow the node role
  role_arns_allowed = [aws_iam_role.eks_node.arn]

  # EC2/EBS services need grants during volume lifecycle
  service_grant_conditions = [
    {
      sid        = "AllowEc2ToUseKeyGrants"
      principals = ["ec2.amazonaws.com", "ebs.amazonaws.com"]
      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey",
        "kms:CreateGrant",
        "kms:ListGrants",
        "kms:RevokeGrant"
      ]
      resources = ["*"]
      condition = { "Bool" = { "kms:GrantIsForAWSResource" = ["true"] } }
    }
  ]

  tags = var.tags
}
