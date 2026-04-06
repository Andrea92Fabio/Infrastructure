variable "repository_names" {
  description = "List of ECR repository names to create (supports namespaces via /)."
  type        = list(string)
  validation {
    condition = alltrue([
      for n in var.repository_names :
      can(regex("^(?:[a-z0-9]+(?:[._-][a-z0-9]+)*/)*[a-z0-9]+(?:[._-][a-z0-9]+)*$", n))
    ])
    error_message = "Repo names must be lowercase/digits; separators . _ - ; optional namespaces with /."
  }
}
variable "kms_key_arn" {
  description = "KMS key ARN to use for ECR encryption (required if alias not provided)."
  type        = string
  default     = null
}

variable "kms_key_alias" {
  description = "KMS key alias (e.g., alias/decyda-dev-ecr). If provided, it will be resolved to an ARN and used."
  type        = string
  default     = null
}


variable "image_tag_mutability" {
  description = "Whether image tags can be overwritten."
  type        = string
  default     = "MUTABLE"
  validation {
    condition     = contains(["MUTABLE", "IMMUTABLE"], var.image_tag_mutability)
    error_message = "image_tag_mutability must be MUTABLE or IMMUTABLE."
  }
}
variable "scan_on_push" {
  description = "Enable image scanning on push."
  type        = bool
  default     = true
}
variable "lifecycle_policy_keep_last" {
  description = "How many images to retain per repository."
  type        = number
  default     = 10
}
variable "force_delete" {
  description = "If true, allows repository to be destroyed even if it contains images."
  type        = bool
  default     = false
}
variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}
variable "project" {
  description = "Project name for tagging and naming"
  type        = string
}
variable "env" {
  description = "Environment name (e.g., dev, prod)"
  type        = string
}
