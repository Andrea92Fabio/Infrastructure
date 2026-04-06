# NAT Gateways
resource "aws_nat_gateway" "nat_gateway" {
  count = var.network_nat_gateways

  allocation_id = aws_eip.nat_gateway_ip.*.id[count.index]
  subnet_id     = aws_subnet.public_subnet.*.id[(length(aws_subnet.public_subnet) - 1) - count.index]

  tags = merge(local.computed_tags, {
    "Name" = var.network_vpc_name
  })

  depends_on = [
    aws_internet_gateway.igw,
    aws_subnet.public_subnet,
    aws_eip.nat_gateway_ip
  ]
}

resource "aws_eip" "nat_gateway_ip" {
  count = var.network_nat_gateways

  tags = merge(local.computed_tags, {
    "Name" = var.network_vpc_name
  })
}
