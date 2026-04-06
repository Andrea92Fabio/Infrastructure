variable "namespace" {
  description = "Namespace for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "identifier" {
  description = "Database identifier"
  type        = string
}

variable "database_name" {
  description = "Name of the database"
  type        = string
}

variable "db_username" {
  description = "Master username for the database"
  type        = string
}

variable "db_instance_class" {
  description = "Instance class for the RDS instance"
  type        = string
}

variable "allocated_storage" {
  description = "Initial allocated storage in GB"
  type        = number
}

variable "max_allocated_storage" {
  description = "Maximum allocated storage for autoscaling"
  type        = number
}

variable "storage_type" {
  description = "Storage type (gp2, gp3, io1, io2)"
  type        = string
}

variable "engine" {
  description = "RDS engine type (e.g., postgres, mariadb, mysql)"
  type        = string
}

variable "engine_version" {
  description = "Engine version for the selected RDS engine"
  type        = string
}

variable "allowed_security_group_ids" {
  description = "Security group IDs allowed to access the database"
  type        = list(string)
  default     = []
}

variable "allowed_cidr_blocks" {
  description = "CIDR blocks allowed to access the database"
  type        = list(string)
  default     = []
}

variable "multi_az" {
  description = "Enable multi-AZ deployment"
  type        = bool
  default     = false
}

variable "deletion_protection" {
  description = "Enable deletion protection"
  type        = bool
  default     = false
}

variable "skip_final_snapshot" {
  description = "Skip final snapshot on deletion"
  type        = bool
  default     = true
}

variable "backup_retention_period" {
  description = "Backup retention period in days"
  type        = number
  default     = 1
}

variable "manage_master_user_password" {
  description = "Let AWS manage the master user password"
  type        = bool
  default     = true
}

variable "create_kms_key" {
  description = "Create KMS key for encryption"
  type        = bool
  default     = true
}

variable "create_secrets_manager_secret" {
  description = "Create Secrets Manager secret for connection details"
  type        = bool
  default     = true
}

variable "create_cloudwatch_alarms" {
  description = "Create CloudWatch alarms"
  type        = bool
  default     = false
}

variable "performance_insights_enabled" {
  description = "Enable Performance Insights"
  type        = bool
  default     = false
}

variable "monitoring_interval" {
  description = "Enhanced monitoring interval in seconds"
  type        = number
  default     = 0
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "eu-south-1"
}

variable "terraform_version" {
  description = "Terraform version for tagging"
  type        = string
  default     = "1.0"
}

variable "terraform_module_version" {
  description = "Terraform module version for tagging"
  type        = string
  default     = "1.0"
}

variable "kms_additional_principal_arn" {
  description = "Additional IAM principal ARN for KMS key access"
  type        = string
  default     = ""
}

variable "apply_immediately" {
  description = "Apply database modifications immediately"
  type        = bool
  default     = true
}

variable "allow_major_version_upgrade" {
  description = "Allow major version upgrades"
  type        = bool
  default     = true
}

variable "port" {
  description = "Database port"
  type        = number
}
