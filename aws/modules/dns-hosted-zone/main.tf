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

locals {
  delegation_set_id = var.enabled && var.public ? (
    var.delegation_set_id != null ? var.delegation_set_id : (
      var.create_delegation_set ? aws_route53_delegation_set.this[0].id : null
    )
  ) : null

  hosted_zone = var.public ? aws_route53_zone.this : (
    var.authoritative_vpcs ? aws_route53_zone.private : aws_route53_zone.private_non_authoritative
  )

  caa_issue_records     = var.ca_issuers != null ? formatlist("0 issue \"%s\"", var.ca_issuers) : []
  caa_issuewild_records = var.ca_wildcard_issuers != null ? formatlist("0 issuewild \"%s\"", var.ca_wildcard_issuers) : []
  caa_records           = concat(local.caa_issue_records, local.caa_issuewild_records)
}

resource "aws_route53_delegation_set" "this" {
  count = var.enabled && var.public && var.create_delegation_set ? 1 : 0

  reference_name = coalesce(var.delegation_set_caller_reference, var.zone_domain_name)

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_route53_zone" "this" {
  # checkov:skip=CKV2_AWS_38: no support for DNSSEC yet
  count = var.enabled && var.public ? 1 : 0

  name              = "${var.zone_domain_name}."
  comment           = var.description
  delegation_set_id = local.delegation_set_id
  force_destroy     = true
  tags              = module.label.tags
}

resource "aws_route53_record" "domain_delegation" {
  count = var.enabled && var.public && var.create_delegation_record ? 1 : 0

  zone_id = var.parent_zone_id
  name    = aws_route53_zone.this[0].name
  type    = "NS"
  ttl     = 300
  records = aws_route53_zone.this[0].name_servers
}

resource "aws_route53_record" "caa" {
  count = var.enabled && var.public && var.create_caa_record && length(local.caa_records) > 0 ? 1 : 0

  zone_id = aws_route53_zone.this[0].zone_id
  name    = aws_route53_zone.this[0].name
  type    = "CAA"
  ttl     = 86400

  records = local.caa_records
}

resource "aws_route53_zone" "private" {
  # checkov:skip=CKV2_AWS_38: no support for DNSSEC yet
  # checkov:skip=CKV2_AWS_39: false positive, private zone
  count = var.enabled && !var.public && var.authoritative_vpcs ? 1 : 0

  name          = "${var.zone_domain_name}."
  comment       = var.description
  force_destroy = true
  tags          = module.label.tags

  dynamic "vpc" {
    for_each = var.vpcs
    content {
      vpc_id     = vpc.value.id
      vpc_region = vpc.value.region
    }
  }
}

resource "aws_route53_zone" "private_non_authoritative" {
  # checkov:skip=CKV2_AWS_38: no support for DNSSEC yet
  # checkov:skip=CKV2_AWS_39: false positive, private zone
  count = var.enabled && !var.public && !var.authoritative_vpcs ? 1 : 0

  name          = "${var.zone_domain_name}."
  comment       = var.description
  force_destroy = true
  tags          = module.label.tags

  dynamic "vpc" {
    for_each = var.vpcs
    content {
      vpc_id     = vpc.value.id
      vpc_region = vpc.value.region
    }
  }

  lifecycle {
    ignore_changes = [vpc]
  }
}
