# Public route tables for LBs
resource "aws_route_table" "public_route_table" {
  vpc_id = aws_vpc.vpc.id

  tags = merge(
    local.computed_tags, {
      "Name" = "${var.network_vpc_name}-nat-gateway"
  })
}

# This routes all outbound traffic to non-local destinations
# from the public subnet through an internet gateway.
resource "aws_route" "internet_gateway_route" {
  route_table_id         = aws_route_table.public_route_table.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

# Associates all the public subnets with the public route table
resource "aws_route_table_association" "public_subnet" {
  count = length(var.network_availability_zones)

  subnet_id      = aws_subnet.public_subnet.*.id[count.index]
  route_table_id = aws_route_table.public_route_table.id
}

# Private route tables for internal resources
resource "aws_route_table" "private_route_table" {
  count = var.network_nat_gateways > 0 ? length(var.network_availability_zones) : 0

  vpc_id = aws_vpc.vpc.id

  tags = merge(
    local.computed_tags, {
      "Name" = "private-${count.index}"
  })
}

# This routes all outbound traffic to non-local destinations from the private subnet through nat gateways (if any).
# Routes are targeting NAT Gateways cycling on given one(s), starting from the one in the last created availability zone,
# because that is where nodes start being placed in and it makes sense for one node clusters.
#
# E.g. Routes with 3 availability zones, 1 NAT Gateway
# Route in subnet 0 targets 0.0.0.0/0 to NAT Gateway 0 which is placed in subnet 2
# Route in subnet 1 targets 0.0.0.0/0 to NAT Gateway 0 which is placed in subnet 2
# Route in subnet 2 targets 0.0.0.0/0 to NAT Gateway 0 which is placed in subnet 2
#
resource "aws_route" "nat_gateway_route" {
  count = var.network_nat_gateways > 0 ? length(var.network_availability_zones) : 0

  route_table_id         = aws_route_table.private_route_table[count.index].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_nat_gateway.nat_gateway.*.id[count.index % var.network_nat_gateways]
}

# Associates each private subnets with its related private route table
resource "aws_route_table_association" "private_subnet" {
  count = var.network_nat_gateways > 0 ? length(var.network_availability_zones) : 0

  subnet_id      = aws_subnet.private_subnet.*.id[(length(aws_subnet.private_subnet) - 1) - count.index]
  route_table_id = aws_route_table.private_route_table[count.index].id
}

// Database routes

resource "aws_route_table" "database_private_route_table" {
  vpc_id = aws_vpc.vpc.id

  tags = merge(local.computed_tags, {
    "Name" = "${var.network_vpc_name}-database"
  })
}

# Associates all the private subnets with the private route table
resource "aws_route_table_association" "database_private_subnet" {
  count = length(var.network_availability_zones)

  subnet_id      = aws_subnet.database_private_subnet.*.id[count.index]
  route_table_id = aws_route_table.database_private_route_table.id
}
