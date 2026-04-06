variable "enabled" {
  description = "Create the role if set to `true`"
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

variable "name" {
  description = "Base name for the role"
  type        = string
  default     = "cloud-custodian"
}

variable "permissions_boundary" {
  description = "ARN of the policy boundary"
  type        = string
  default     = null
}

variable "principal_role_arn" {
  description = "ARN of the IAM role in the central account that will assume the Cloud Custodian role"
  type        = string
}

variable "pass_roles" {
  description = "ARNs of the IAM roles to be passed (see `iam:PassRole`)"
  type        = list(string)
}
