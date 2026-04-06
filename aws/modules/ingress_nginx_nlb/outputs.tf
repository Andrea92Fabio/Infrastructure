output "nlb_hostname" {
  value = try(data.kubernetes_service.svc.status[0].load_balancer[0].ingress[0].hostname, "")
}

output "acm_arn_used" {
  value = data.aws_acm_certificate.cert.arn
}
