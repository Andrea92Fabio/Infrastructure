module "label" {
  source      = "../label"
  enabled     = var.enabled
  namespace   = var.namespace
  tenant      = var.tenant
  environment = var.environment
  stage       = var.stage
  context     = var.context
  name        = var.name
}

resource "aws_acm_certificate" "default" {
  count                     = var.enabled ? 1 : 0
  domain_name               = var.domain_name
  validation_method         = var.validation_method
  subject_alternative_names = var.subject_alternative_names
  tags                      = module.label.tags

  options {
    certificate_transparency_logging_preference = var.certificate_transparency_logging_enabled ? "ENABLED" : "DISABLED"
  }

  lifecycle {
    create_before_destroy = true
  }
}

locals {
  process_domain_validation_options = var.enabled && var.process_domain_validation_options && var.validation_method == "DNS"
  domain_validation_options = local.process_domain_validation_options ? {
    for dvo in aws_acm_certificate.default[0].domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  } : {}
}

resource "aws_route53_record" "default" {
  for_each = local.domain_validation_options

  zone_id         = var.zone_id
  ttl             = var.ttl
  allow_overwrite = true
  name            = each.value.name
  type            = each.value.type
  records         = [each.value.record]
}

resource "aws_acm_certificate_validation" "default" {
  count                   = local.process_domain_validation_options && var.wait_for_certificate_issued ? 1 : 0
  certificate_arn         = join("", aws_acm_certificate.default[*].arn)
  validation_record_fqdns = [for record in aws_route53_record.default : record.fqdn]
}
