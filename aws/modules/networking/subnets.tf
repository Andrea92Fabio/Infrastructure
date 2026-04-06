resource "aws_subnet" "public_subnet" {
  count = var.network_nat_gateways > 0 ? length(var.network_availability_zones) : 0

  vpc_id            = aws_vpc.vpc.id
  cidr_block        = cidrsubnet(var.network_address_space, var.network_zone_cidr_bits, length(var.network_availability_zones) + count.index)
  availability_zone = var.network_availability_zones[count.index]

  tags = merge(local.computed_tags, {
    "Name" = "public-${count.index}"
    "Type" = var.network_nat_subnet_type_tag
  })
}

resource "aws_subnet" "private_subnet" {
  count             = length(var.network_availability_zones)
  vpc_id            = aws_vpc.vpc.id
  cidr_block        = cidrsubnet(var.network_address_space, var.network_zone_cidr_bits, count.index)
  availability_zone = var.network_availability_zones[count.index]

  tags = merge(local.computed_tags, {
    "Name" = "private-${count.index}",
    "Type" = var.network_subnet_type_tag
  })
}

resource "aws_subnet" "database_private_subnet" {
  count             = length(var.network_availability_zones)
  vpc_id            = aws_vpc.vpc.id
  cidr_block        = cidrsubnet(var.network_address_space, var.network_zone_cidr_bits, pow(2, var.network_zone_cidr_bits) - count.index - 1)
  availability_zone = var.network_availability_zones[count.index]

  tags = merge(local.computed_tags, {
    "Name" = "private-database-${count.index}"
  })
}

resource "aws_db_subnet_group" "database_private_subnet_group" {
  name       = local.computed_database_private_subnet_group_name
  subnet_ids = aws_subnet.database_private_subnet.*.id

  tags = merge(local.computed_tags, {
    Name = local.computed_database_private_subnet_group_name
  })
}
