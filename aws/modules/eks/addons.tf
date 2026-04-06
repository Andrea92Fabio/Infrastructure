resource "aws_eks_addon" "this" {
  for_each     = var.eks_addons
  cluster_name = aws_eks_cluster.this.name
  addon_name   = each.key

  # Pin if provided; else let AWS choose latest compatible
  addon_version = length(each.value.version) > 0 ? each.value.version : null

  # Map our single knob to both lifecycle conflict fields
  resolve_conflicts_on_create = each.value.resolve_conflicts
  resolve_conflicts_on_update = each.value.resolve_conflicts

  # let us pass a role ARN specifically for addons that need it (EBS CSI)
  service_account_role_arn = lookup(var.eks_addon_service_account_role_arns, each.key, null)

  tags = var.tags

  #avoid racing before at least the base node group exists
  depends_on = [
    aws_eks_node_group.this,
    aws_eks_pod_identity_association.ebs
  ]
}
