terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.0"
    }
  }
}

# Data sources
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

locals {
  db_identifier = "${var.namespace}-${var.environment}-${var.engine}"

  computed_tags = merge(
    {
      Name        = local.db_identifier
      Namespace   = var.namespace
      Environment = var.environment
      ManagedBy   = "Terraform"
    },
    var.tags
  )

  # Connection scheme for connection string (postgresql:// or mysql://)
  engine_conn_scheme = {
    postgres = "postgresql"
    mariadb  = "mysql"
    mysql    = "mysql"
  }

  conn_scheme = lookup(local.engine_conn_scheme, var.engine, var.engine)

  # --- Parameter group family resolution per engine ---
  engine_major       = split(".", var.engine_version)[0]
  engine_major_minor = join(".", slice(split(".", var.engine_version), 0, 2))

  # Correct parameter group family name for each engine type
  parameter_group_family_map = {
    postgres = "postgres${local.engine_major}"
    mariadb  = "mariadb${local.engine_major_minor}"
    mysql    = "mysql${local.engine_major_minor}"
  }

  parameter_group_family = lookup(
    local.parameter_group_family_map,
    var.engine,
    "${var.engine}${local.engine_major}"
  )

  # existing database subnet group name from networking
  database_subnet_group_name = var.database_subnet_group_name != null ? var.database_subnet_group_name : "${var.namespace}-${var.environment}-rds-subnet-group"
}

# random password for dev
resource "random_password" "master_password" {
  count   = var.manage_master_user_password ? 0 : (var.db_password == null ? 1 : 0)
  length  = 16
  special = true
}

# Simplified KMS Key for dev environment
resource "aws_kms_key" "shared_db_key" {
  count = var.create_kms_key ? 1 : 0

  description             = "Dev KMS key for RDS and Secrets Manager - ${local.db_identifier}"
  deletion_window_in_days = 7 # Shorter for dev
  enable_key_rotation     = true
  multi_region            = false # Single region for dev

  tags = local.computed_tags

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      # Root account access and SSO Administrator access
      {
        Sid    = "EnableIAMUserPermissions"
        Effect = "Allow"
        Principal = {
          AWS = [
            "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root",
            var.kms_additional_principal_arn
          ]
        }
        Action   = "kms:*"
        Resource = "*"
      },

      # RDS service access
      {
        Sid    = "AllowRDSService"
        Effect = "Allow"
        Principal = {
          Service = "rds.amazonaws.com"
        }
        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:DescribeKey",
          "kms:CreateGrant",
          "kms:ListGrants",
          "kms:RevokeGrant"
        ]
        Resource = "*"
      },
      # Secrets Manager service access
      {
        Sid    = "AllowSecretsManagerService"
        Effect = "Allow"
        Principal = {
          Service = "secretsmanager.amazonaws.com"
        }
        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:DescribeKey",
          "kms:CreateGrant",
          "kms:ListGrants",
          "kms:RevokeGrant"
        ]
        Resource = "*"
      },
      # Simplified app services access for dev
      {
        Sid    = "AllowDevAppServicesAccess"
        Effect = "Allow"
        Principal = {
          AWS = "*"
        }
        Action = [
          "kms:Decrypt",
          "kms:DescribeKey"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:userid" = "${data.aws_caller_identity.current.account_id}"
          }
        }
      }
    ]
  })
}

resource "aws_kms_alias" "shared_db_key" {
  count         = var.create_kms_key ? 1 : 0
  name          = "alias/${var.namespace}-${var.environment}-db-key"
  target_key_id = aws_kms_key.shared_db_key[0].key_id
}


resource "aws_security_group" "rds_sg" {
  name_prefix = "${local.db_identifier}-sg-"
  description = "Security group for ${title(var.engine)} RDS instance ${local.db_identifier}"
  vpc_id      = var.vpc_id


  dynamic "ingress" {
    for_each = var.allowed_security_group_ids
    content {
      from_port       = var.port
      to_port         = var.port
      protocol        = "tcp"
      security_groups = [ingress.value]
      description     = "${title(var.engine)} access from SG ${ingress.value}"
    }
  }

  # Allow access from developer IPs if specified
  dynamic "ingress" {
    for_each = var.allowed_cidr_blocks
    content {
      from_port   = var.port
      to_port     = var.port
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
      description = "${title(var.engine)} access from ${ingress.value}"
    }
  }

  tags = local.computed_tags

  lifecycle {
    create_before_destroy = true
  }
}

# Database subnet group
resource "aws_db_subnet_group" "main" {
  count = var.database_subnet_group_name == null ? 1 : 0

  name       = "${local.db_identifier}-subnet-group"
  subnet_ids = var.database_subnet_ids

  tags = merge(
    local.computed_tags,
    {
      Name = "${local.db_identifier}-subnet-group"
    }
  )
}

resource "aws_db_parameter_group" "main" {
  count = var.create_db_parameter_group ? 1 : 0

  name   = "${local.db_identifier}-params-pg${split(".", var.engine_version)[0]}-v3"
  family = local.parameter_group_family
  #family      = "mariadb${split(".", var.engine_version)[0]}"
  description = "Parameter group for ${local.db_identifier}"

  dynamic "parameter" {
    for_each = var.parameters
    content {
      name  = parameter.value["name"]
      value = parameter.value["value"]
    }
  }

  tags = local.computed_tags

  lifecycle {
    create_before_destroy = true
  }
}

# Development-optimized RDS Instance
resource "aws_db_instance" "db" {
  identifier     = var.identifier
  engine         = var.engine
  engine_version = var.engine_version
  instance_class = var.db_instance_class

  # Database Configuration
  db_name  = var.database_name
  username = var.db_username
  password = var.manage_master_user_password ? null : coalesce(
    var.db_password,
    try(random_password.master_password[0].result, null)
  )
  port = var.port

  # Storage Configuration - Development optimized
  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  storage_type          = var.storage_type
  storage_encrypted     = var.storage_encrypted
  kms_key_id            = var.create_kms_key && var.storage_encrypted ? aws_kms_key.shared_db_key[0].arn : var.kms_key_id
  iops                  = var.iops
  storage_throughput    = var.storage_throughput

  # Network Configuration
  db_subnet_group_name = coalesce(
    var.database_subnet_group_name,
    try(aws_db_subnet_group.main[0].name, null)
  )
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  publicly_accessible    = var.publicly_accessible # Allow public access for dev if needed
  availability_zone      = var.multi_az ? null : var.availability_zone

  # High Availability disabled for dev to save cost
  multi_az = var.multi_az

  # Backup Configuration
  backup_retention_period  = var.backup_retention_period
  backup_window            = var.backup_window
  maintenance_window       = var.maintenance_window
  copy_tags_to_snapshot    = var.copy_tags_to_snapshot
  delete_automated_backups = var.delete_automated_backups
  deletion_protection      = var.deletion_protection

  # Upgrades
  auto_minor_version_upgrade  = var.auto_minor_version_upgrade
  allow_major_version_upgrade = var.allow_major_version_upgrade

  # Monitoring
  monitoring_interval                   = var.monitoring_interval
  monitoring_role_arn                   = var.monitoring_interval > 0 ? var.monitoring_role_arn : null
  enabled_cloudwatch_logs_exports       = var.enabled_cloudwatch_logs_exports
  performance_insights_enabled          = var.performance_insights_enabled
  performance_insights_kms_key_id       = var.performance_insights_enabled ? (var.create_kms_key ? aws_kms_key.shared_db_key[0].arn : var.performance_insights_kms_key_id) : null
  performance_insights_retention_period = var.performance_insights_enabled ? var.performance_insights_retention_period : null

  # Master user management
  manage_master_user_password   = var.manage_master_user_password
  master_user_secret_kms_key_id = var.manage_master_user_password && var.create_kms_key ? aws_kms_key.shared_db_key[0].arn : var.master_user_secret_kms_key_id

  # Parameter Group
  parameter_group_name = var.create_db_parameter_group ? aws_db_parameter_group.main[0].name : var.parameter_group_name

  # Snapshots - Skip for dev
  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = var.skip_final_snapshot ? null : "${var.identifier}-final-${formatdate("YYYY-MM-DD", timestamp())}"
  snapshot_identifier       = var.snapshot_identifier

  dynamic "restore_to_point_in_time" {
    for_each = var.restore_to_point_in_time != null ? [var.restore_to_point_in_time] : []
    content {
      source_db_instance_identifier = restore_to_point_in_time.value.source_db_instance_identifier
      restore_time                  = lookup(restore_to_point_in_time.value, "restore_time", null)
      use_latest_restorable_time    = lookup(restore_to_point_in_time.value, "use_latest_restorable_time", null)
    }
  }

  apply_immediately = var.apply_immediately

  tags = local.computed_tags

  lifecycle {
    ignore_changes = [
      final_snapshot_identifier,
      password
    ]
  }

  timeouts {
    create = "60m" # Shorter timeouts for dev
    delete = "40m"
    update = "60m"
  }
}

resource "aws_secretsmanager_secret" "db_connection" {
  count = var.create_secrets_manager_secret ? 1 : 0

  name        = "${var.namespace}-${var.environment}-${var.engine}-connection"
  description = "${title(var.engine)} connection details for ${local.db_identifier}"

  kms_key_id              = var.create_kms_key ? aws_kms_key.shared_db_key[0].key_id : var.secrets_manager_kms_key_id
  recovery_window_in_days = 0 # Delete immediately in dev

  tags = local.computed_tags
}

resource "aws_secretsmanager_secret_version" "db_connection" {
  count = var.create_secrets_manager_secret ? 1 : 0

  secret_id = aws_secretsmanager_secret.db_connection[0].id

  secret_string = jsonencode({
    username   = aws_db_instance.db.username,
    password   = var.manage_master_user_password ? "MANAGED_BY_AWS" : coalesce(var.db_password, try(random_password.master_password[0].result, "")),
    engine     = var.engine,
    host       = aws_db_instance.db.address,
    port       = aws_db_instance.db.port,
    dbname     = aws_db_instance.db.db_name,
    identifier = aws_db_instance.db.identifier,
    endpoint   = aws_db_instance.db.endpoint,

    # Simple connection string for dev
    #connection_string = var.manage_master_user_password ? "postgresql://${aws_db_instance.postgres.username}@${aws_db_instance.postgres.address}:${aws_db_instance.postgres.port}/${aws_db_instance.postgres.db_name}" : "postgresql://${aws_db_instance.postgres.username}:${coalesce(var.db_password, try(random_password.master_password[0].result, ""))}@${aws_db_instance.postgres.address}:${aws_db_instance.postgres.port}/${aws_db_instance.postgres.db_name}"

    connection_string = (
      var.manage_master_user_password
      ? format("%s://%s@%s:%d/%s",
        local.conn_scheme,
        aws_db_instance.db.username,
        aws_db_instance.db.address,
        aws_db_instance.db.port,
        aws_db_instance.db.db_name
      )
      : format("%s://%s:%s@%s:%d/%s",
        local.conn_scheme,
        aws_db_instance.db.username,
        coalesce(var.db_password, try(random_password.master_password[0].result, "")),
        aws_db_instance.db.address,
        aws_db_instance.db.port,
        aws_db_instance.db.db_name
      )
    )
  })

  lifecycle {
    ignore_changes = [secret_string]
  }
}

# CloudWatch alarms for dev
resource "aws_cloudwatch_metric_alarm" "database_cpu" {
  count               = var.create_cloudwatch_alarms ? 1 : 0
  alarm_name          = "${local.db_identifier}-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "3" # More lenient
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = "300"
  statistic           = "Average"
  threshold           = var.cpu_alarm_threshold
  alarm_description   = "CPU utilization high for ${local.db_identifier}"
  alarm_actions       = var.alarm_actions
  treat_missing_data  = "notBreaching"

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.db.identifier
  }

  tags = local.computed_tags
}
