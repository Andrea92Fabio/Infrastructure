variable "region" {
  type        = string
  description = "AWS region"
  default     = "eu-south-1"
}

variable "namespace" {
  description = "Namespace or project tag"
  type        = string
  default     = "decyda"
}

variable "tenant" {
  description = "ID element (Rarely used, not included by default). A customer identifier, indicating who this instance of a resource is for"
  type        = string
  default     = "k8s"
}

variable "environment" {
  description = "Environment, e.g. `uw2`, `us-west-2`, OR `prod`, `staging`, `dev`, `uat`"
  type        = string
  default     = "dev"
}

variable "stage" {
  description = "Stage, e.g. `prod`, `staging`, `dev`, OR `source`, `build`, `test`, `deploy`, `release`"
  type        = string
  default     = null
}

# Cluster
variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
}

variable "cluster_version" {
  description = "EKS control plane version"
  type        = string
}

# Nodegroup
variable "instance_types" {
  description = "EC2 instance types for the managed node group"
  type        = list(string)
}

variable "desired_size" {
  description = "Desired node count"
  type        = number
}

variable "min_size" {
  description = "Minimum node count"
  type        = number
}

variable "max_size" {
  description = "Maximum node count"
  type        = number
}

variable "node_ami_type" {
  description = "AMI type for the EKS managed node group"
  type        = string
  default     = "AL2023_x86_64_STANDARD"
  validation {
    condition = contains([
      "AL2023_x86_64_STANDARD",
      "AL2023_x86_64_GPU",
      "AL2023_ARM_64_STANDARD",
      "AL2023_ARM_64_GPU",
      "BOTTLEROCKET_x86_64",
      "BOTTLEROCKET_ARM_64"
    ], var.node_ami_type)
    error_message = "node_ami_type must be one of the supported EKS values for your Kubernetes version."
  }
}

# Optional toggles (we pass these to the module)
variable "bootstrap_self_managed_addons" {
  type    = bool
  default = false
}

variable "enable_envelope_kms" {
  type    = bool
  default = false
}

variable "enable_custom_ebs_kms" {
  type    = bool
  default = false
}

# Optional Access API principals
variable "eks_admin_principal_arn" {
  description = "IAM principal ARN with admin access to the cluster via EKS Access Entry"
  type        = string
  default     = ""
}

variable "eks_pipeline_principal_arn" {
  description = "IAM principal ARN for CI/CD pipeline access to the cluster via EKS Access Entry"
  type        = string
  default     = ""
}

variable "state_component" {
  description = "Name used to compose the remote-state bucket (e.g., networking)"
  type        = string
}

variable "enable_spot_ng" {
  type = bool
}

variable "spot_min_size" {
  description = "Minimum node count for the Spot node group"
  type        = number
}

variable "spot_desired_size" {
  description = "Desired node count for the Spot node group"
  type        = number
}

variable "spot_max_size" {
  description = "Maximum node count for the Spot node group"
  type        = number
}

variable "spot_instance_types" {
  description = "Allowed EC2 instance types for the Spot node group"
  type        = list(string)
}
