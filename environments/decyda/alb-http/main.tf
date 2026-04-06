############################################
# Environment: ALB (Terraform-managed)
# - Provision ALB for future services (EC2/ECS/Lambda etc.)
# - EKS uses NLB; NO TargetGroupBinding here; NO AWS LB Controller required
# - IP target group kept ready, but listeners return fixed 200 by default
#   (see module variable: reserved_only = true)
###########################################

locals {
  name = "${var.project}-${var.env}-alb"
  tags = merge({ Project = var.project, Environment = var.env }, var.tags)
}

# --- Remote state: network ---
data "terraform_remote_state" "network" {
  backend = "s3"
  config = {
    bucket = var.network_state_bucket
    key    = var.network_state_key
    region = var.network_state_region
  }
}

# --- Resolve VPC ---
locals {
  vpc_id_from_state = try(
    data.terraform_remote_state.network.outputs.vpc_id,
    try(data.terraform_remote_state.network.outputs.vpc, null)
  )
  vpc_id = var.vpc_id != "" ? var.vpc_id : local.vpc_id_from_state
}

# --- Resolve Public Subnets ---
locals {
  public_subnets_from_state = coalescelist(
    try(data.terraform_remote_state.network.outputs.public_subnet_ids, []),
    try(data.terraform_remote_state.network.outputs.public_subnets, []),
    try(data.terraform_remote_state.network.outputs.public_subnet_id_list, []),
    try(data.terraform_remote_state.network.outputs.public_subnets_ids, [])
  )
}

data "aws_subnets" "public_elb_tag" {
  filter {
    name   = "vpc-id"
    values = [local.vpc_id]
  }
  filter {
    name   = "tag:kubernetes.io/role/elb"
    values = ["1", "true"]
  }
}

data "aws_subnets" "public_name_tag" {
  filter {
    name   = "vpc-id"
    values = [local.vpc_id]
  }
  filter {
    name   = "tag:Name"
    values = ["*public*", "*Public*"]
  }
}

locals {
  public_subnet_ids = coalescelist(
    var.public_subnet_ids,
    local.public_subnets_from_state,
    data.aws_subnets.public_elb_tag.ids,
    data.aws_subnets.public_name_tag.ids
  )
}

# --- Prefer ACM from networking remote state (fallback to local ACM module) ---
locals {
  certificate_arn_from_state = try(data.terraform_remote_state.network.outputs.acm_arn, "")

  existing_acm_arn = "arn:aws:acm:eu-south-1:089648475292:certificate/bb28691c-9f99-4d19-971d-07050dc74f1a"

}

# --- ACM certificate (Terraform-managed, DNS skipped for now) conditional only if no valid one exists
module "acm" {
  source = "../../../aws/modules/acm-request-certificate"

  count = local.existing_acm_arn == "" ? 1 : 0

  enabled     = true
  namespace   = var.project
  tenant      = var.project
  environment = var.env
  stage       = "ALB"
  name        = "wildcard"

  domain_name       = var.certificate_domain # "*.dev.decyda.com"
  validation_method = "DNS"

  # Skipping DNS record creation for now (external-dns/ArgoCD will handle later)
  process_domain_validation_options = false

  # Avoid waiting for validation to finish
  wait_for_certificate_issued = false

  # Leaving zone_id unset so it doesn’t try to manage Route53
  # zone_id = var.route53_zone_id  # comment out or remove
}

module "alb" {
  source                = "../../../aws/modules/alb_http"
  name                  = local.name
  vpc_id                = local.vpc_id
  public_subnet_ids     = local.public_subnet_ids
  allowed_ingress_cidrs = var.allowed_ingress_cidrs
  tags                  = local.tags


  enable_https = true
  certificate_arn = coalesce(
    local.certificate_arn_from_state,
    local.existing_acm_arn,
    try(module.acm[0].arn, "")
  )

  # keep ALB "present but idle"
  # Listeners will return a fixed 200 until you set this to false
  reserved_only = true

}

# --- Notes for future activation ---
# To activate ALB for a non-EKS service later:
# 1) Set reserved_only = false in the module block above
# 2) Add listener rules and forward actions to a service-specific target group
# 3) Do NOT install AWS Load Balancer Controller unless you plan to bind ALB to Kubernetes via TGB

# --- (Optional) ACM fallback reminder ---
# Later, once Route53 and external-dns are active:
#  Set process_domain_validation_options = true
#  Add zone_id = var.route53_zone_id
#  Set wait_for_certificate_issued = true
#  Remove existing_acm_arn override if using managed cert
