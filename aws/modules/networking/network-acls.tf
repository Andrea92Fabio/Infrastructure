# ICMP protocol = 1
# TCP protocol = 6

resource "aws_network_acl" "load_balancers" {
  count = var.network_nat_gateways > 0 ? 1 : 0

  vpc_id     = aws_vpc.vpc.id
  subnet_ids = aws_subnet.public_subnet.*.id

  # Inbound rules
  # Defaults standard port ALLOWs

  # Load balancers

  ingress {
    protocol   = 6
    rule_no    = 700
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 443
    to_port    = 443
    icmp_type  = 0
    icmp_code  = 0
    #ipv6_cidr_block = ""
  }

  # Ephemeral ports (need to be open to allow traffic, see: https://docs.aws.amazon.com/vpc/latest/userguide/vpc-network-acls.html)

  ingress {
    protocol   = 6
    rule_no    = 800
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 1024
    to_port    = 65535
    icmp_type  = 0
    icmp_code  = 0
    #ipv6_cidr_block = ""
  }

  # NAT Gateways


  ingress {
    protocol   = -1
    rule_no    = 1000
    action     = "allow"
    cidr_block = var.network_address_space
    from_port  = 0
    to_port    = 0
    icmp_type  = 0
    icmp_code  = 0
    #ipv6_cidr_block = ""
  }

  # Outbound rules

  dynamic "egress" {
    for_each = var.network_acl_outbound_rules != null ? [] : [
    "1"]

    content {
      protocol   = -1
      rule_no    = 500
      action     = "allow"
      cidr_block = "0.0.0.0/0"
      from_port  = 0
      to_port    = 0
      icmp_type  = 0
      icmp_code  = 0
      #ipv6_cidr_block = ""
    }
  }
  # Configure any rule that we want
  dynamic "egress" {
    for_each = var.network_acl_outbound_rules != null ? var.network_acl_outbound_rules : []

    content {
      protocol   = egress.value["protocol"]
      rule_no    = egress.value["rule_no"]
      action     = egress.value["action"]
      cidr_block = egress.value["cidr_block"]
      from_port  = egress.value["from_port"]
      to_port    = egress.value["to_port"]
    }
  }

  tags = merge(local.computed_tags, {
    Name = "load-balancers"
  })
}

resource "aws_network_acl" "public" {

  vpc_id     = aws_vpc.vpc.id
  subnet_ids = aws_subnet.public_subnet.*.id

  # Inbound
  # Defaults standard port ALLOWs

  dynamic "ingress" {
    for_each = var.network_nat_gateways > 0 ? [] : [
    "1"]
    content {
      protocol   = 6
      rule_no    = 700
      action     = "allow"
      cidr_block = "0.0.0.0/0"
      from_port  = 443
      to_port    = 443
      icmp_type  = 0
      icmp_code  = 0
      #ipv6_cidr_block = ""
    }
  }

  ingress {
    protocol   = 6
    rule_no    = 600
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 8080
    to_port    = 8080
    icmp_type  = 0
    icmp_code  = 0
    #ipv6_cidr_block = ""
  }

  # Ephemeral ports (need to be open to allow traffic, see: https://docs.aws.amazon.com/vpc/latest/userguide/vpc-network-acls.html)

  ingress {
    protocol   = 6
    rule_no    = 800
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 1024
    to_port    = 65535
    icmp_type  = 0
    icmp_code  = 0
    #ipv6_cidr_block = ""
  }

  dynamic "ingress" {
    for_each = var.network_acl_inbound_rules != null ? var.network_acl_inbound_rules : []

    content {
      protocol   = ingress.value["protocol"]
      rule_no    = ingress.value["rule_no"]
      action     = ingress.value["action"]
      cidr_block = ingress.value["cidr_block"]
      from_port  = ingress.value["from_port"]
      to_port    = ingress.value["to_port"]
      icmp_type  = 0
      icmp_code  = 0
      #ipv6_cidr_block = ""
    }
  }

  # Outbound rules
  dynamic "egress" {
    for_each = var.network_acl_outbound_rules != null ? [] : [
    "1"]

    content {
      protocol   = -1
      rule_no    = 500
      action     = "allow"
      cidr_block = "0.0.0.0/0"
      from_port  = 0
      to_port    = 0
      icmp_type  = 0
      icmp_code  = 0
      #ipv6_cidr_block = ""
    }
  }

  dynamic "egress" {
    for_each = var.network_acl_outbound_rules != null ? var.network_acl_outbound_rules : []

    content {
      protocol   = egress.value["protocol"]
      rule_no    = egress.value["rule_no"]
      action     = egress.value["action"]
      cidr_block = egress.value["cidr_block"]
      from_port  = egress.value["from_port"]
      to_port    = egress.value["to_port"]
    }
  }

  tags = merge(local.computed_tags, {
    Name = "private"
  })

}
