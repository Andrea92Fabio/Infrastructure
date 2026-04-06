resource "aws_eks_node_group" "this" {
  cluster_name    = aws_eks_cluster.this.name
  node_group_name = var.node_group_name
  node_role_arn   = aws_iam_role.eks_node.arn
  subnet_ids      = var.private_subnet_ids

  # Capacity & instance/AMI selection
  capacity_type  = var.capacity_type # "ON_DEMAND" (default) or "SPOT"
  instance_types = var.instance_types
  ami_type       = var.node_ami_type # AL2023 defaults/validation in variables.tf

  # Scaling
  scaling_config {
    desired_size = var.desired_size
    min_size     = var.min_size
    max_size     = var.max_size
  }

  # Launch template with (optional) custom EBS CMK wiring
  launch_template {
    id      = aws_launch_template.ng_lt.id
    version = "1"
  }

  # Safer rolling updates
  force_update_version = true
  update_config { max_unavailable = 1 }

  tags = var.tags

  # Ensure IAM perms are attached before nodegroup create/updates
  depends_on = [
    aws_iam_role_policy_attachment.node_AmazonEKSWorkerNodePolicy,
    aws_iam_role_policy_attachment.node_AmazonEKS_CNI_Policy,
    aws_iam_role_policy_attachment.node_AmazonEC2ContainerRegistryReadOnly
  ]
}

# --- Spot managed node group (optional) ---
resource "aws_eks_node_group" "spot" {
  count         = var.enable_spot_nodegroup ? 1 : 0
  cluster_name  = aws_eks_cluster.this.name
  node_role_arn = aws_iam_role.eks_node.arn

  node_group_name = var.spot_node_group_name
  capacity_type   = "SPOT"
  instance_types  = var.spot_instance_types
  subnet_ids      = var.private_subnet_ids

  scaling_config {
    desired_size = var.spot_desired_size
    min_size     = var.spot_min_size
    max_size     = var.spot_max_size
  }

  launch_template {
    id      = aws_launch_template.spot_ng_lt[0].id
    version = "1"
  }

  update_config {
    max_unavailable = 1
  }

  # Optional: help you target workloads to Spot nodes
  # labels = { "lifecycle" = "spot" }

  # Optional (provider must support it): keep most critical pods off Spot
  # taint {
  #   key    = "spotOnly"
  #   value  = "true"
  #   effect = "NO_SCHEDULE"
  # }

  tags = merge(var.tags, { "CapacityType" = "SPOT" })
}
