# Core infrastructure variables
variable "namespace" {
  description = "Namespace tag"
  type        = string
  default     = "decyda"
}

variable "environment" {
  description = "Environment"
  type        = string
  default     = "dev"
}

variable "tags" {
  description = "Additional tags to apply to resources"
  type        = map(string)
  default     = {}
}

# Additional principal ARN
variable "kms_additional_principal_arn" {
  description = "Additional IAM principal ARN for KMS key access"
  type        = string
  default     = ""
}

# Networking configuration
variable "vpc_id" {
  description = "VPC ID where RDS will be deployed"
  type        = string
}

variable "database_subnet_group_name" {
  description = "Name of the existing database subnet group"
  type        = string
  default     = null
}

variable "availability_zone" {
  description = "The Availability Zone of the RDS instance"
  type        = string
  default     = null
}

variable "multi_az" {
  description = "Specifies if the RDS instance is multi-AZ"
  type        = bool
  default     = false
}

# Database configuration - Dev optimized defaults
variable "identifier" {
  description = "RDS instance identifier"
  type        = string
}

variable "database_name" {
  description = "Name of the database to create"
  type        = string
  default     = "app_dev_db"
}

variable "db_username" {
  description = "Database master username"
  type        = string
}

variable "db_password" {
  description = "Database master password "
  type        = string
  sensitive   = true
  default     = null
}

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "port" {
  description = "The port on which the DB accepts connections"
  type        = number
}

# Security configuration
variable "allowed_security_group_ids" {
  description = "List of security group IDs allowed to access the database"
  type        = list(string)
  default     = []
}

variable "allowed_cidr_blocks" {
  description = "List of CIDR blocks allowed to access database"
  type        = list(string)
  default     = []
}

variable "publicly_accessible" {
  description = "Whether the DB instance is publicly accessible"
  type        = bool
  default     = false
}

# Parameter Groups
variable "create_db_parameter_group" {
  description = "Whether to create a database parameter group"
  type        = bool
  default     = true
}

variable "parameter_group_name" {
  description = "Name of existing DB parameter group to associate"
  type        = string
  default     = null
}

variable "parameters" {
  description = "List of DB parameters to apply"
  type        = list(map(string))
  default     = []
}

# Storage configuration
variable "allocated_storage" {
  description = "Allocated storage in GB"
  type        = number
  default     = 20
}

variable "max_allocated_storage" {
  description = "Maximum allocated storage in GB for autoscaling"
  type        = number
  default     = 100
}

variable "storage_type" {
  description = "Storage type"
  type        = string
  default     = "gp2"
}

variable "storage_encrypted" {
  description = "Whether to encrypt storage"
  type        = bool
  default     = true
}

variable "iops" {
  description = "The amount of provisioned IOPS"
  type        = number
  default     = null
}

variable "storage_throughput" {
  description = "Storage throughput value for gp3 storage type"
  type        = number
  default     = null
}

variable "engine" {
  description = "Database engine (e.g., postgres, mariadb, mysql)"
  type        = string
}

variable "engine_version" {
  description = "Exact engine version (e.g., 16.6 for Postgres, 11.4.8 for MariaDB)"
  type        = string
}

# KMS Configuration - Simplified for dev
variable "create_kms_key" {
  description = "Whether to create a KMS key for RDS encryption"
  type        = bool
  default     = true
}

variable "kms_key_id" {
  description = "Existing KMS key identifier for storage encryption"
  type        = string
  default     = null
}

variable "kms_key_deletion_window" {
  description = "The waiting period before KMS key deletion (shorter for dev)"
  type        = number
  default     = 7
}

variable "kms_multi_region" {
  description = "Indicates whether the KMS key is a multi-Region key"
  type        = bool
  default     = false
}

# Password Management - Simpler for dev
variable "manage_master_user_password" {
  description = "Set to true to allow RDS to manage the master user password in Secrets Manager"
  type        = bool
  default     = false
}

variable "master_user_secret_kms_key_id" {
  description = "KMS key identifier to encrypt the master user password secret in Secrets Manager"
  type        = string
  default     = null
}

# Secrets Manager
variable "create_secrets_manager_secret" {
  description = "Whether to create Secrets Manager secret for DB connection details"
  type        = bool
  default     = true
}

variable "secrets_manager_kms_key_id" {
  description = "KMS key ID for Secrets Manager secret encryption"
  type        = string
  default     = null
}

variable "secret_recovery_window_days" {
  description = "Number of days before secret deletion "
  type        = number
  default     = 0
}

# Backup Configuration
variable "backup_retention_period" {
  description = "Backup retention period in days (minimal for dev)"
  type        = number
  default     = 1
}

variable "backup_window" {
  description = "The daily time range during which automated backups are created"
  type        = string
  default     = "07:00-08:00"
}

variable "maintenance_window" {
  description = "The weekly time range during which system maintenance can occur"
  type        = string
  default     = "sat:10:00-sat:11:00"
}

variable "copy_tags_to_snapshot" {
  description = "Copy all Instance tags to snapshots"
  type        = bool
  default     = true
}

variable "delete_automated_backups" {
  description = "Specifies whether to remove automated backups immediately after DB deletion"
  type        = bool
  default     = true
}

variable "deletion_protection" {
  description = "Enable deletion protection"
  type        = bool
  default     = false
}

variable "skip_final_snapshot" {
  description = "Skip final DB snapshot before deletion"
  type        = bool
  default     = true
}

variable "snapshot_identifier" {
  description = "Create database from this snapshot"
  type        = string
  default     = null
}

# Maintenance and Upgrades - More permissive for dev
variable "auto_minor_version_upgrade" {
  description = "Apply minor engine upgrades automatically"
  type        = bool
  default     = true
}

variable "allow_major_version_upgrade" {
  description = "Allow major version upgrades"
  type        = bool
  default     = true
}

variable "apply_immediately" {
  description = "Apply database modifications immediately"
  type        = bool
  default     = true
}

# Monitoring Configuration - Minimal for dev
variable "monitoring_interval" {
  description = "Enhanced monitoring interval in seconds (0 = disabled for cost saving)"
  type        = number
  default     = 0
}

variable "monitoring_role_arn" {
  description = "ARN for the IAM role for enhanced monitoring"
  type        = string
  default     = null
}

variable "enabled_cloudwatch_logs_exports" {
  description = "List of log types to export to CloudWatch"
  type        = list(string)
  default     = []
}

variable "performance_insights_enabled" {
  description = "Enable Performance Insights"
  type        = bool
  default     = false
}

variable "performance_insights_kms_key_id" {
  description = "KMS key for Performance Insights data encryption"
  type        = string
  default     = null
}

variable "performance_insights_retention_period" {
  description = "Performance Insights data retention period in days"
  type        = number
  default     = 7
}

# CloudWatch Alarms - Usually disabled for dev
variable "create_cloudwatch_alarms" {
  description = "Whether to create CloudWatch alarms"
  type        = bool
  default     = false
}

variable "alarm_actions" {
  description = "Actions to execute when alarm triggers"
  type        = list(string)
  default     = []
}

variable "ok_actions" {
  description = "Actions to execute when alarm clears"
  type        = list(string)
  default     = []
}

# Alarm thresholds - More lenient for dev
variable "cpu_alarm_threshold" {
  description = "CPU alarm threshold percentage"
  type        = number
  default     = 90
}

variable "connection_alarm_threshold" {
  description = "Connection count alarm threshold"
  type        = number
  default     = 15
}

variable "freeable_memory_alarm_threshold" {
  description = "Freeable memory alarm threshold in bytes"
  type        = number
  default     = 134217728 # 128MB
}

# Legacy compatibility
variable "disk_queue_alarm_threshold" {
  description = "Disk queue depth alarm threshold"
  type        = number
  default     = 64
}

variable "database_subnet_ids" {
  description = "List of subnet IDs for the database subnet group"
  type        = list(string)
  default     = []
}

variable "restore_to_point_in_time" {
  description = "Point-in-time restore configuration"
  type = object({
    source_db_instance_identifier = string
    restore_time                  = optional(string)
    use_latest_restorable_time    = optional(bool)
  })
  default = null
}
