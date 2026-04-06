module "ingress_nginx_nlb" {
  source          = "../../../aws/modules/ingress_nginx_nlb"
  region          = var.region
  cluster_name    = var.cluster_name
  acm_domain_name = var.acm_domain_name
}
