variable "region" {
  type = string
}
variable "project" {
  type = string
}
variable "env" {
  type = string
}
variable "repository_names" {
  type        = list(string)
  description = "ECR repos to create"
}
variable "image_tag_mutability" {
  type    = string
  default = "MUTABLE"
}
variable "scan_on_push" {
  type    = bool
  default = true
}
variable "lifecycle_policy_keep_last" {
  type    = number
  default = 10
}
variable "force_delete" {
  type    = bool
  default = false
}
variable "extra_tags" {
  type    = map(string)
  default = {}
}
variable "kms_key_arn" {
  type        = string
  description = "KMS CMK ARN for ECR encryption"
  default     = null
}
