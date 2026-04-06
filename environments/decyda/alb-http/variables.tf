variable "region" {
  type = string
}

variable "project" {
  type = string
}

variable "env" {
  type = string
}

variable "cluster_name" {
  type = string
}

# Remote-state pointers for the NETWORK stack
variable "network_state_bucket" {
  type = string
}
variable "network_state_key" {
  type = string
}
variable "network_state_region" {
  type = string
}

# Optional overrides (leave empty to auto-resolve from network state)
variable "vpc_id" {
  type    = string
  default = ""
}

variable "public_subnet_ids" {
  type    = list(string)
  default = []
}

variable "allowed_ingress_cidrs" {
  type    = list(string)
  default = ["0.0.0.0/0"]
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "route53_zone_id" {
  description = "Hosted zone ID for dev.decyda.com"
  type        = string
}

variable "certificate_domain" {
  description = "Domain for ACM cert (wildcard)"
  type        = string
}
