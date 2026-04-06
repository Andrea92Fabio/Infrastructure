variable "region" {
  description = "AWS region hosting the main infrastructure"
  type        = string
}

variable "namespace" {
  description = "Namespace or project tag"
  type        = string
}

variable "tenant" {
  description = "ID element (Rarely used, not included by default). A customer identifier, indicating who this instance of a resource is for"
  type        = string
}

variable "environment" {
  description = "Environment, e.g. `uw2`, `us-west-2`, OR `prod`, `staging`, `dev`, `uat`"
  type        = string
}

variable "stage" {
  description = "Stage, e.g. `prod`, `staging`, `dev`, OR `source`, `build`, `test`, `deploy`, `release`"
  type        = string
  default     = null
}

variable "terraform_version" {
  description = "Version of the Terraform CLI being used"
  type        = string
}

variable "terraform_module_version" {
  description = "Version of Terraform modules being used"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR of the VPC where resources will be placed"
  type        = string
}

variable "dns_domain" {
  description = "Domain name for creating a public hosted zone"
  type        = string
}

variable "create_delegation_set" {
  description = <<-EOF
    Create a DNS Delegation Set.
    Optional if `public` is set to `true`.
    Ignored if `public` is set to `false`.
    EOF
  type        = bool
  default     = false
}

variable "app_security_group_ids" {
  description = "Security group IDs for app access to RDS"
  type        = list(string)
  default     = []
}
