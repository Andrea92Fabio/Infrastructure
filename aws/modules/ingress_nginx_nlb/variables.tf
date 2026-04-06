variable "region" {
  type = string
}

variable "cluster_name" {
  type = string
}

variable "acm_domain_name" {
  type = string
}

variable "namespace" {
  type    = string
  default = "ingress-nginx"
}

variable "release_name" {
  type    = string
  default = "ingress-nginx"
}
