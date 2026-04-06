variable "enabled" {
  description = "Create the role if set to `true`"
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
  description = "Base name for the role and associated policies"
  type        = string
  default     = "eks-route53"
}

variable "description" {
  description = "Description of the role"
  type        = string
  default     = "A role to be assumed a Kubernetes service account, granting write access to one or more Route53 zones"
}

variable "permissions_boundary" {
  description = "ARN of the policy boundary"
  type        = string
  default     = null
}

variable "additional_policy_arns" {
  description = "A list of ARNs for additional security policies to be attached to the role"
  type        = list(string)
  default     = []
}

variable "additional_inline_policies" {
  description = "Additional security policies to be attached as inline policies to the role. The key is the policy name, the value is the policy JSON document."
  type        = map(string)
  default     = {}
}

variable "iam_oidc_provider_arn" {
  description = "The ARN that AWS assigned to the IAM OIDC provider we intend to use"
  type        = string
}

variable "kubernetes_oidc_provider" {
  description = "OIDC provider ID (URL based) for Kubernetes federated authentication"
  type        = string
}

variable "kubernetes_namespace" {
  description = "Namespace where the Kubernetes serviceaccount lives"
  type        = string
}

variable "kubernetes_serviceaccount" {
  description = "Kubernetes serviceaccount that will assume the role"
  type        = string
}

variable "hosted_zone_arns" {
  description = "ARNs of the hosted zones where we want the Route53 management deployment to be able to update records in."
  type        = list(string)
  default     = ["arn:aws:route53:::hostedzone/*"]
}
