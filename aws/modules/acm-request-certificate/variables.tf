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
  description = "Environment, e.g. `uw2`, `us-west-2`, OR `prod`, `staging`, `dev`, `uat`"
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
  description = "Unique name, used for identifying the certificate"
  type        = string
}

variable "wait_for_certificate_issued" {
  description = "Whether to wait for the certificate to be issued by ACM (the certificate status changed from `Pending Validation` to `Issued`)"
  type        = bool
  default     = false
}

variable "domain_name" {
  description = "A domain name for which the certificate should be issued"
  type        = string
}

variable "validation_method" {
  description = "Method to use for validation, DNS or EMAIL"
  type        = string
  default     = "DNS"
}

variable "process_domain_validation_options" {
  description = "Flag to enable/disable processing of the record to add to the DNS zone to complete certificate validation"
  type        = bool
  default     = true
}

variable "ttl" {
  description = "The TTL of the record to add to the DNS zone to complete certificate validation"
  type        = string
  default     = "300"
}

variable "subject_alternative_names" {
  description = "A list of domains that should be SANs in the issued certificate"
  type        = list(string)
  default     = []
}

variable "zone_id" {
  description = "The zone ID of the desired Route53 Hosted Zone (optional)"
  type        = string
  default     = null
}

variable "certificate_transparency_logging_enabled" {
  description = "Specifies whether certificate details should be added to a certificate transparency log"
  type        = bool
  default     = true
}
