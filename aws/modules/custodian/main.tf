module "label" {
  source      = "../label"
  enabled     = var.enabled
  namespace   = var.namespace
  tenant      = var.tenant
  environment = var.environment
  name        = "custodian"
}
