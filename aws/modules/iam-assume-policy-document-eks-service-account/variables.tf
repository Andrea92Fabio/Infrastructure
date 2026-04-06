variable "enabled" {
  description = "Create the policy document if set to `true`"
  type        = bool
  default     = true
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
