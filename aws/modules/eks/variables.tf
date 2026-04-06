# -------- Cluster --------
variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
}

variable "cluster_version" {
  description = "EKS control plane version"
  type        = string
}

# Networking (use private subnets for control plane ENIs and nodegroups)
variable "private_subnet_ids" {
  description = "Private subnet IDs for the EKS control plane and nodes"
  type        = list(string)
}

# API endpoint exposure (keep configurable)
variable "endpoint_private_access" {
  description = "Whether the EKS API server is reachable from within the VPC"
  type        = bool
  default     = true
}

variable "endpoint_public_access" {
  description = "Whether the EKS API server is publicly reachable"
  type        = bool
  default     = true
}

variable "public_access_cidrs" {
  description = "Allowed CIDRs for the public endpoint (only if endpoint_public_access = true)"
  type        = list(string)
  default     = []
}

# Parity with your earlier behavior
variable "bootstrap_self_managed_addons" {
  description = "Whether to let EKS bootstrap self-managed add-ons"
  type        = bool
  default     = false
}

# -------- Nodegroup --------
variable "node_group_name" {
  description = "Managed node group name"
  type        = string
  default     = "workers"
}

variable "capacity_type" {
  description = "Capacity type for the node group (ON_DEMAND or SPOT)"
  type        = string
  default     = "ON_DEMAND"
  validation {
    condition     = contains(["ON_DEMAND", "SPOT"], var.capacity_type)
    error_message = "capacity_type must be ON_DEMAND or SPOT"
  }
}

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

# -------- KMS toggles --------
variable "enable_custom_ebs_kms" {
  description = "Use a custom CMK for EBS encryption instead of AWS-managed key"
  type        = bool
  default     = false
}

variable "enable_envelope_kms" {
  description = "Create a CMK for Kubernetes secrets envelope encryption"
  type        = bool
  default     = false
}

# -------- Access API principals --------
variable "eks_admin_principal_arn" {
  description = "SSO/IAM principal ARN to grant cluster-admin via EKS Access API"
  type        = string
  default     = ""
}

variable "eks_pipeline_principal_arn" {
  description = "Optional CI/CD principal ARN to grant cluster-admin via EKS Access API"
  type        = string
  default     = ""
}

# -------- Add-ons --------
variable "eks_addons" {
  description = "Managed add-ons to install on the cluster"
  type = map(object({
    version           = string # "" = latest compatible
    resolve_conflicts = string # OVERWRITE | PRESERVE | NONE
  }))
  default = {
    vpc-cni                = { version = "", resolve_conflicts = "OVERWRITE" }
    kube-proxy             = { version = "", resolve_conflicts = "OVERWRITE" }
    coredns                = { version = "", resolve_conflicts = "OVERWRITE" }
    aws-ebs-csi-driver     = { version = "", resolve_conflicts = "OVERWRITE" }
    aws-efs-csi-driver     = { version = "", resolve_conflicts = "OVERWRITE" }
    eks-pod-identity-agent = { version = "", resolve_conflicts = "OVERWRITE" }

  }
}

# -------- Tagging --------
variable "tags" {
  description = "Tags to apply to resources created by the module"
  type        = map(string)
  default     = {}
}

# --- Spot node group toggles ---
variable "enable_spot_nodegroup" {
  description = "Create a second node group backed by EC2 Spot"
  type        = bool
  default     = false
}

variable "spot_node_group_name" {
  description = "Name for the Spot node group"
  type        = string
  default     = "spot-workers"
}

variable "spot_instance_types" {
  description = "Diversified instance types for Spot (improves availability)"
  type        = list(string)
  default     = ["t3.medium", "t3a.medium", "t2.medium"]
}

variable "spot_desired_size" {
  type    = number
  default = 1
}

variable "spot_min_size" {
  type    = number
  default = 0
}

variable "spot_max_size" {
  type    = number
  default = 3
}

variable "eks_addon_service_account_role_arns" {
  description = "Optional map of addon_name -> IAM role ARN to use for the addon's service account (e.g., aws-ebs-csi-driver)."
  type        = map(string)
  default     = {}
}
