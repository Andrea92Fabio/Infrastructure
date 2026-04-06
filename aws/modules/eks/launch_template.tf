resource "aws_launch_template" "ng_lt" {
  name_prefix            = "${var.cluster_name}-ng-"
  update_default_version = true

  block_device_mappings {
    device_name = "/dev/xvda"
    ebs {
      volume_size = 20
      encrypted   = true
      # Use AWS-managed EBS key when custom CMK is disabled.
      # When enabled, pass the submodule's CMK ARN.
      kms_key_id = var.enable_custom_ebs_kms ? try(module.ebs_kms[0].key_arn, null) : null
      # (optional) iops        = 3000
      # (optional) throughput  = 125
    }
  }

  tag_specifications {
    resource_type = "instance"
    tags          = var.tags
  }

  tags = var.tags

  # <- ensure the CMK exists before the LT is planned/applied
  depends_on = [module.ebs_kms]
}

# --- Spot launch template (optional) ---
resource "aws_launch_template" "spot_ng_lt" {
  count                  = var.enable_spot_nodegroup ? 1 : 0
  name_prefix            = "${var.cluster_name}-spot-ng-"
  update_default_version = true

  block_device_mappings {
    device_name = "/dev/xvda"
    ebs {
      volume_size = 20
      encrypted   = true
      # Use AWS-managed EBS key when custom CMK is disabled.
      # When enabled, pass the submodule's CMK ARN.
      kms_key_id = var.enable_custom_ebs_kms ? try(module.ebs_kms[0].key_arn, null) : null
    }
  }

  tag_specifications {
    resource_type = "instance"
    tags          = var.tags
  }

  tags = merge(var.tags, { "NodeGroup" = var.spot_node_group_name })

  # Ensure CMK (when enabled) is created before the LT is evaluated
  depends_on = [module.ebs_kms]
}
