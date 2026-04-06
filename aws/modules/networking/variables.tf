variable "network_vpc_name" {
  type        = string
  default     = null
  description = "Name of the VPC"
}

variable "network_address_space" {
  type        = string
  description = "CIDR of network segment"
}

variable "network_zone_cidr_bits" {
  type        = number
  default     = 2
  description = "Bit to identify network"
}

variable "network_availability_zones" {
  type        = list(string)
  description = "Which AZs to use"
}

variable "network_acl_inbound_rules" {
  type = list(
    object(
      {
        protocol   = string
        rule_no    = number
        action     = string
        from_port  = number
        to_port    = number
        cidr_block = string
      }
    )
  )

  default     = null
  description = "Inbound rules applied to the default ACL of the provisioned VPC. They override the default one. Rule numbers must be < 500 to override."
}

variable "network_acl_outbound_rules" {
  type = list(
    object(
      {
        protocol   = string
        rule_no    = number
        action     = string
        from_port  = number
        to_port    = number
        cidr_block = string
      }
    )
  )

  default     = null
  description = "Outbound rules applied to the default ACL of the provisioned VPC. They override the default one"
}

variable "network_subnet_type_tag" {
  type        = string
  default     = null
  description = "Value for the tag Type of the subnets"
}

variable "network_nat_gateways" {
  type        = number
  default     = 0
  description = "The number of NAT gateways to be provisioned."
}

variable "network_nat_subnet_type_tag" {
  type        = string
  default     = "Nat"
  description = "Value for the tag Type of the NAT public subnets"
}

variable "network_waf_enabled" {
  type        = bool
  default     = false
  description = "Enable the WAF protection"
}

variable "network_waf_rules" {
  type = list(string)
  default = [
    "AWSManagedRulesBotControlRuleSet",
    "AWSManagedRulesAmazonIpReputationList"
  ]
  description = "AWS Managed WAF rules to deploy"
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Tags map associated to the network resources"
}

variable "terraform_modules_version" {
  type        = string
  description = "Terraform modules version used for tagging"
}

variable "terraform_version" {
  type        = string
  description = "Terraform version"
}
