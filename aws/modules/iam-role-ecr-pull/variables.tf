variable "iam_oidc_provider_arn" {
  description = "ARN of the IAM OIDC provider for the EKS cluster"
  type        = string
}

variable "kubernetes_oidc_provider" {
  description = "OIDC provider string (e.g. oidc.eks.eu-south-1.amazonaws.com/id/xxxx)"
  type        = string
}

variable "eks_cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}

variable "k8s_namespace" {
  description = "Kubernetes namespace for the service account"
  type        = string
  default     = "default"
}

variable "k8s_service_account_name" {
  description = "Name of the Kubernetes service account"
  type        = string
  default     = "ecr-reader"
}

