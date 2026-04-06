resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc.id

  tags = merge(local.computed_tags, {
    "Name" = var.network_vpc_name
  })
}
