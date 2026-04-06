variable "description" {
  type = string
}

variable "alias" {
  type    = string
  default = null
}

variable "root_account_id" {
  type = string
}

variable "multi_region" {
  type = bool
}

variable "role_arns_allowed" {
  type    = list(string)
  default = []
}

# List of grant/policy helper rules. Each item:
# { sid, principals, actions, resources, condition }
variable "service_grant_conditions" {
  type = list(object({
    sid        = string
    principals = list(string) # e.g., ["ec2.amazonaws.com","ebs.amazonaws.com"]
    actions    = list(string) # e.g., ["kms:CreateGrant","kms:ListGrants",...]
    resources  = list(string) # usually ["*"]
    condition  = map(any)     # e.g., { "Bool" = { "kms:GrantIsForAWSResource" = ["true"] } }
  }))
  default = []
}

variable "tags" {
  type    = map(string)
  default = {}
}
