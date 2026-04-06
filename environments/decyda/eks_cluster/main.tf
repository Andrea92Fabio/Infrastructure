module "label" {
  source      = "../../../aws/modules/label"
  enabled     = true
  namespace   = var.namespace
  tenant      = var.tenant
  environment = var.environment
  stage       = var.stage
  name        = var.cluster_name
  tags        = {}
}

module "eks" {
  source = "../../../aws/modules/eks"

  # Cluster
  cluster_name                  = var.cluster_name
  cluster_version               = var.cluster_version
  private_subnet_ids            = local.private_subnet_ids
  bootstrap_self_managed_addons = var.bootstrap_self_managed_addons

  # Nodegroup
  node_group_name = "workers"
  capacity_type   = "ON_DEMAND"
  instance_types  = var.instance_types
  desired_size    = var.desired_size
  min_size        = var.min_size
  max_size        = var.max_size
  node_ami_type   = var.node_ami_type

  # KMS (you can flip these on day-one if you want; they default to false)
  enable_envelope_kms   = var.enable_envelope_kms
  enable_custom_ebs_kms = var.enable_custom_ebs_kms

  # Access API principals (optional)
  eks_admin_principal_arn    = var.eks_admin_principal_arn
  eks_pipeline_principal_arn = var.eks_pipeline_principal_arn

  # Add-ons (use module defaults = latest compatible), or pass an override map later
  # eks_addons = {
  #   vpc-cni            = { version = "", resolve_conflicts = "OVERWRITE" }
  #   kube-proxy         = { version = "", resolve_conflicts = "OVERWRITE" }
  #   coredns            = { version = "", resolve_conflicts = "OVERWRITE" }
  #   aws-ebs-csi-driver = { version = "", resolve_conflicts = "OVERWRITE" }
  # }

  # Enable Spot node group
  enable_spot_nodegroup = true
  spot_node_group_name  = "spot-workers"
  spot_instance_types   = var.spot_instance_types
  spot_min_size         = var.spot_min_size
  spot_desired_size     = var.spot_desired_size
  spot_max_size         = var.spot_max_size

  eks_addon_service_account_role_arns = {
    "aws-ebs-csi-driver" = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${var.cluster_name}-ebs-csi-pod-id"
  }



  tags = module.label.tags

  providers = {
    aws = aws
  }
}

module "iam_role_ecr_pull" {
  source                   = "../../../aws/modules/iam-role-ecr-pull"
  eks_cluster_name         = module.eks.cluster_name
  iam_oidc_provider_arn    = module.eks.oidc_provider_arn
  kubernetes_oidc_provider = "oidc.eks.eu-south-1.amazonaws.com/id/${replace(module.eks.oidc_id, "https://", "")}"
  k8s_namespace            = "default"
  k8s_service_account_name = "ecr-reader"
}

