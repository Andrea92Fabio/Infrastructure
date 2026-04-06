variable "name" {
  description = "Base name for ALB resources (short!)"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs for the ALB"
  type        = list(string)
}

variable "allowed_ingress_cidrs" {
  description = "CIDRs allowed to hit the ALB"
  type        = list(string)
  default     = []
}

variable "enable_https" {
  description = "Enable HTTPS listener and HTTP->HTTPS redirect"
  type        = bool
  default     = false
}

variable "certificate_arn" {
  description = "ACM certificate ARN"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}

variable "reserved_only" {
  description = "If true, ALB is provisioned for future use; default action is a fixed 200 response. No service is attached."
  type        = bool
  default     = true
}
