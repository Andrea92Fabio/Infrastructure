# Fetch subnets tagged for database use
data "aws_subnets" "database" {
  filter {
    name   = "vpc-id"
    values = [data.terraform_remote_state.networking.outputs.vpc_id]
  }

  tags = {
    Class = "database"
  }
}

# Remote state data source to get networking outputs
data "terraform_remote_state" "networking" {
  backend = "s3"
  config = {
    bucket = "decyda-networking-dev-terraform-state"
    key    = "network.tfstate"
    region = "eu-south-1"
  }
}

data "aws_subnets" "private" {
  filter {
    name   = "vpc-id"
    values = [data.terraform_remote_state.networking.outputs.vpc_id]
  }

  tags = {
    Class = "private"
  }
}

data "aws_subnet" "private" {
  for_each = toset(data.aws_subnets.private.ids)
  id       = each.value
}

locals {
  private_subnet_cidrs = [for s in data.aws_subnet.private : s.cidr_block]
}

module "rds" {
  source = "../../../aws/modules/storage/rds"

  namespace   = var.namespace
  environment = var.environment

  # Networking from remote state
  vpc_id                     = data.terraform_remote_state.networking.outputs.vpc_id
  database_subnet_group_name = null
  database_subnet_ids        = data.aws_subnets.database.ids

  # Database configuration
  identifier        = var.identifier
  database_name     = var.database_name
  db_username       = var.db_username
  db_instance_class = var.db_instance_class
  port              = var.port

  # Storage configuration
  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  storage_type          = var.storage_type
  engine                = var.engine
  engine_version        = var.engine_version


  # Security
  allowed_security_group_ids = []
  allowed_cidr_blocks        = local.private_subnet_cidrs

  # Dev-optimized settings
  multi_az                = var.multi_az
  deletion_protection     = var.deletion_protection
  skip_final_snapshot     = var.skip_final_snapshot
  backup_retention_period = var.backup_retention_period

  # Password and encryption management
  manage_master_user_password   = var.manage_master_user_password
  create_kms_key                = var.create_kms_key
  create_secrets_manager_secret = var.create_secrets_manager_secret

  # Monitoring (minimal for dev)
  create_cloudwatch_alarms     = var.create_cloudwatch_alarms
  performance_insights_enabled = var.performance_insights_enabled
  monitoring_interval          = var.monitoring_interval

  kms_additional_principal_arn = var.kms_additional_principal_arn

  tags = var.tags
}
