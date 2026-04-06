output "nlb_hostname" {
  value = module.ingress_nginx_nlb.nlb_hostname
}

output "acm_arn_used" {
  value = module.ingress_nginx_nlb.acm_arn_used
}
