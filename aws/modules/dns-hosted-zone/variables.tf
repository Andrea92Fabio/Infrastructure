variable "enabled" {
  description = "Set to `false` to prevent the module from creating any resources"
  type        = bool
  default     = true
}

variable "namespace" {
  description = "Namespace or project tag"
  type        = string
  default     = null
}

variable "tenant" {
  description = "ID element (Rarely used, not included by default). A customer identifier, indicating who this instance of a resource is for"
  type        = string
  default     = null
}

variable "environment" {
  description = "Environment tag: dev, qa or prod"
  type        = string
  default     = null
}

variable "stage" {
  description = "Stage, e.g. `prod`, `staging`, `dev`, OR `source`, `build`, `test`, `deploy`, `release`"
  type        = string
  default     = null
}

variable "context" {
  type        = any
  default     = null
  description = <<-EOT
    Single object for setting entire label context at once.
    See description of individual variables for details.
    Leave string and numeric variables as `null` to use default value.
    Individual variable settings (non-null) override settings in context object,
    except for attributes, tags, and additional_tag_map, which are merged.
  EOT
}

variable "name" {
  description = "Name of the hosted zone for tagging purposes"
  type        = string
}

variable "description" {
  description = "Description for the hosted zone"
  type        = string
  default     = null
}

variable "zone_domain_name" {
  description = "Domain name to use for creating the hosted zone"
  type        = string
}

variable "public" {
  description = <<-EOF
    If `true`, create an public hosted zone.
    If `false`, create an private hosted zone within the specified VPC(s).
    EOF
  type        = bool
  default     = true
}

variable "delegation_set_id" {
  description = <<-EOF
    Use this DNS delegation set for the hosted zone instead of creating one.
    The specified delegation set must belong to the same AWS account.
    Optional if `public` is set to `true`.
    Ignored if `public` is set to `false`.
    EOF
  type        = string
  default     = null
}

variable "delegation_set_caller_reference" {
  description = <<-EOF
    (Optional) This is a reference name used in Caller Reference (helpful for identifying single delegation set amongst others).
    If null, the caller reference is set to the DNS domain.
    EOF
  type        = string
  default     = null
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

variable "vpcs" {
  description = <<-EOF
    Associate a private hosted zone to the specified VPC(s).
    Ignored if `public` is set to `true`.
    Required if `public` is set to `false`.
    EOF
  type = set(object({
    id     = string
    region = string
  }))
  default = []
}

variable "authoritative_vpcs" {
  description = <<-EOT
    Only applicable for private DNS zones (when `public` is set to `false`).
    If `true`, the list of associated `vpcs` is authoritative (enforced on application).
    If `false`, additional VPCs can be later associated to the zone externally
    (this is useful for cross-account DNS zone VPC association). Any changes to the
    list of `vpcs` will be ignored after the initial application.
    EOT
  type        = bool
  default     = true
}

variable "create_delegation_record" {
  description = <<-EOF
    Create an NS record for domain delegation in the parent hosted zone.
    Optional if `public` is set to `true`.
    Ignored if `public` is set to `false`.
    EOF
  type        = bool
  default     = false
}

variable "parent_zone_id" {
  description = <<-EOF
    ID of the parent hosted zone for creating domain delegation records.
    The parent zone must belong to the same AWS account, and the provided `zone_domain_name` for this zone must be a subdomain in the domain of the parent zone.
    Required if `create_delegation_record` is set to `true`.
    Ignored if `create_delegation_record` is set to `false`.
    EOF
  type        = string
  default     = null
}

variable "create_caa_record" {
  description = <<-EOF
    Create a Certification Authority Authorization (CAA) DNS record in the public hosted zone.
    Optional if `public` is set to `true`.
    Ignored if `public` is set to `false`.
    EOF
  type        = bool
  default     = false
}

variable "ca_issuers" {
  description = <<-EOF
    A white list of Certification Authorities (CA) that are permitted to issue certificates for the domain or subdomain managed by the public hosted zone.
    A special CA value of `";"` can be added to the list to prohibit any CA from issuing certificates.
    Passing an empty list (`[]`) or `null` is equivalent to not creating any entries.
    Optional if `create_caa_record` is set to `true`.
    Ignored if `create_caa_record` is set to `false`.
    EOF
  type        = list(string)
  default = [
    "amazon.com",
  ]
}

variable "ca_wildcard_issuers" {
  description = <<-EOF
    A white list of Certification Authorities (CA) that are permitted to issue wildcard certificates for the domain or subdomain managed by the public hosted zone.
    A special CA value of `";"` can be added to the list to prohibit any CA from issuing wildcard certificates.
    Passing an empty list (`[]`) or `null` is equivalent to not creating any entries.
    Optional if `create_caa_record` is set to `true`.
    Ignored if `create_caa_record` is set to `false`.
    EOF
  type        = list(string)
  default = [
    "amazon.com",
  ]
}

variable "create_kms_key" {
  description = "Create the KMS key (in us-east-1)"
  type        = bool
  default     = true
}

variable "kms_key_arn" {
  description = "(optional) KMS Key ARN, only used if `create_kms_key` is `false`"
  type        = string
  default     = null
}

variable "kms_key_name" {
  description = "(optional) KMS Key Name, only used if `create_kms_key` is `true`"
  type        = string
  default     = "route53-query-logs"
}

variable "usage_principals" {
  description = "A list of IAM principals that are granted access to use the KMS key for encryption and decryption, only used if `create_kms_key` is `true`"
  type        = list(string)
  default     = ["logs.us-east-1.amazonaws.com"]
}

variable "admin_principals" {
  description = "A list of IAM principals that are granted access to administer the KMS key, only used if `create_kms_key` is `true`"
  type        = list(string)
  default     = []
}

variable "create_resource_policy" {
  description = "Create the route53 resource policy (in `us-east-1`)"
  type        = bool
  default     = true
}

variable "resource_policy_name" {
  description = "Name of the resource policy"
  type        = string
  default     = "route53"
}

variable "create_log_group" {
  description = "Create the log group (in us-east-1)"
  type        = bool
  default     = true
}

variable "log_group_arn" {
  description = "(optional) Log Group ARN (must be in `us-east-1`)"
  type        = string
  default     = null
}

variable "log_retention_in_days" {
  description = "Log group retention period in days, `null` or `0` is forever, only used if `create_log_group` is `true`"
  type        = number
  default     = 0
}

variable "log_group_prefix" {
  description = "Prefix to use for the log group name"
  type        = string
  default     = "/aws/route53"
}

variable "enable_query_log" {
  description = "Enble Route53 Query Logging (Public Zones Only)"
  type        = bool
  default     = false
}
