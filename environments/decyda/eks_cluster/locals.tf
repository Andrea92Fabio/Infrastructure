locals {
  account_id      = data.aws_caller_identity.current.account_id
  autoscaling_slr = "arn:${data.aws_partition.current.partition}:iam::${local.account_id}:role/aws-service-role/autoscaling.amazonaws.com/AWSServiceRoleForAutoScaling"

  network_outputs    = data.terraform_remote_state.network.outputs
  vpc_id             = try(local.network_outputs.vpc_id, null)
  private_subnet_ids = try(local.network_outputs.private_subnets, null)
}
