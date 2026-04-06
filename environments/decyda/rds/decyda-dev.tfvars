# Environment metadata
namespace                    = "decyda"
environment                  = "dev"
kms_additional_principal_arn = "arn:aws:iam::089648475292:role/aws-reserved/sso.amazonaws.com/eu-west-2/AWSReservedSSO_AWSAdministratorAccess_df4907e180b6796f"

# Database configuration
engine            = "mariadb"  # postgres
engine_version    = "10.11.10" # 16.4
identifier        = "decyda-dev-mariadb"
database_name     = "decyda_dev_db"
db_username       = "devuser"
db_instance_class = "db.t3.micro"
port              = 3306 # 5432 for postgresql

# Storage configuration - development optimized
allocated_storage     = 20
max_allocated_storage = 50
storage_type          = "gp2"

# Security - empty lists for now, add actual security group IDs if needed
allowed_security_group_ids = []
allowed_cidr_blocks        = []

# Development-friendly settings
multi_az                    = false
deletion_protection         = false
skip_final_snapshot         = true
backup_retention_period     = 1
apply_immediately           = false # Apply changes during the next maintenance window
allow_major_version_upgrade = true  # Allow major version upgrades during maintenance

# Password and encryption management
manage_master_user_password   = true # Let AWS manage the password
create_kms_key                = true # Create KMS key for encryption
create_secrets_manager_secret = true # Store connection details in Secrets Manager

# Minimal monitoring for dev to save costs
create_cloudwatch_alarms     = false
performance_insights_enabled = false
monitoring_interval          = 0

# Tags
tags = {
  Environment = "development"
  Purpose     = "application-database"
  Owner       = "dev-team"
  CostCenter  = "development"
}

