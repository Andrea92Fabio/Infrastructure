variable "enabled" {
  description = "Set to `false` to prevent the module from creating any resources"
  type        = bool
  default     = true
}

variable "namespace" {
  description = "Namespace or project tag"
  type        = string
}

variable "tenant" {
  description = "ID element (Rarely used, not included by default). A customer identifier, indicating who this instance of a resource is for"
  type        = string
  default     = null
}

variable "environment" {
  description = "Environment tag: dev, qa or prod"
  type        = string
}

variable "account_config_bucket_name" {
  description = "S3 bucket containing the static configuration file for Cloud Custodian"
  type        = string
}

variable "account_config_path" {
  description = "S3 object path of the static configuration file for Cloud Custodian"
  type        = string
}

variable "mailer_config_path" {
  description = "S3 object path of the static configuration file for Cloud Custodian"
  type        = string
  default     = null
}

variable "mailer_prod_config_path" {
  description = "S3 object path of the static configuration file for Cloud Custodian"
  type        = string
  default     = null
}

variable "c7n_logs_bucket_name" {
  description = "S3 bucket to store CloudCustodian logs"
  type        = string
}

variable "c7n_logs_kms_key_arn" {
  description = "KMS key to encrypt CloudCustodian logs in default region"
  type        = string
}

variable "default_target_environment" {
  description = "Environment to deploy policies to. It can be `all` to deploy all configured environments at once, or a single specific environment like `dev` or `uat`."
  type        = string
  default     = "all"
}
