module "label" {
  source      = "../../../aws/modules/label"
  enabled     = true
  namespace   = var.namespace
  tenant      = var.tenant
  environment = var.environment
  stage       = var.stage
}

data "aws_availability_zones" "available" {}

locals {
  common_tags = { for k, v in module.label.tags : k => v if k != "Name" }

  # Limit to 3 AZs
  azs      = chunklist(data.aws_availability_zones.available.names, 3)[0]
  az_count = length(local.azs)
}

module "subnet_addrs" {
  source  = "hashicorp/subnets/cidr"
  version = "1.0.0"

  base_cidr_block = var.vpc_cidr
  networks = [
    {
      name : "public"
      new_bits : 8
    },
    {
      name : "database"
      new_bits : 8
    },
    {
      name : "private"
      new_bits : 4
    }
  ]
}

locals {
  public_network_cidr   = module.subnet_addrs.network_cidr_blocks["public"]
  database_network_cidr = module.subnet_addrs.network_cidr_blocks["database"]
  private_network_cidr  = module.subnet_addrs.network_cidr_blocks["private"]
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "< 6.6"

  name = module.label.id
  cidr = var.vpc_cidr
  azs  = local.azs

  public_subnets = [
    for num in range(local.az_count) :
    cidrsubnet(local.public_network_cidr, 2, num)
  ]
  database_subnets = [
    for num in range(local.az_count) :
    cidrsubnet(local.database_network_cidr, 2, num)
  ]
  private_subnets = [
    for num in range(local.az_count) :
    cidrsubnet(local.private_network_cidr, 4, num)
  ]

  manage_default_network_acl    = true
  manage_default_security_group = true

  enable_nat_gateway   = true
  single_nat_gateway   = false
  enable_dns_hostnames = true
  enable_dns_support   = true

  enable_flow_log = false # TODO create the bucket and enable flow logs
  #  flow_log_destination_arn  = join("/", [local.vpcflow_logs_bucket_arn, join("-", compact([var.stage, var.environment])), "main"])
  #  flow_log_destination_type = "s3"

  # Our RDS module will create that
  create_database_subnet_group = false

  # We may need this later for peering to a VPC in another region
  create_database_subnet_route_table = true

  public_subnet_tags = {
    "Class" : "public"
  }
  database_subnet_tags = {
    "Class" : "database"
  }
  private_subnet_tags = {
    "Class" : "private"
  }
  tags = local.common_tags

  providers = {
    aws = aws
  }
}

module "dns_zone" {
  source = "../../../aws/modules/dns-hosted-zone"

  enabled               = true
  namespace             = var.namespace
  tenant                = var.tenant
  environment           = var.environment
  name                  = "default"
  description           = "Public facing domain"
  zone_domain_name      = var.dns_domain
  public                = true
  create_delegation_set = var.create_delegation_set
  create_caa_record     = true
  create_log_group      = false

  providers = {
    aws = aws
  }
}


module "acm" {
  source = "../../../aws/modules/acm-request-certificate"

  enabled                           = false # TODO wait until NS delegation is in place
  namespace                         = var.namespace
  environment                       = var.environment
  name                              = "default"
  zone_id                           = module.dns_zone.zone_id
  domain_name                       = var.dns_domain
  subject_alternative_names         = ["*.${var.dns_domain}"]
  process_domain_validation_options = true
  wait_for_certificate_issued       = true
  ttl                               = 60

  providers = {
    aws = aws
  }
}
