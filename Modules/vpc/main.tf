# VPC
resource "aws_vpc" "demo" {
  cidr_block           = var.lab_vpc.cidr_block
  enable_dns_hostnames = var.lab_vpc.enable_dns_hostnames
  enable_dns_support   = var.lab_vpc.enable_dns_support
  tags                 = var.lab_vpc.tags
}

# Locals
locals {
  number_of_public_subnets  = length(var.lab_vpc.availability_zones)
  number_of_private_subnets = length(var.lab_vpc.availability_zones)
}

# Internet Gateway
resource "aws_internet_gateway" "demo_igw" {
  vpc_id = aws_vpc.demo.id
  tags = {
    Name = "demo-igw"
  }
}

# Public Subnets
resource "aws_subnet" "public" {
  count             = local.number_of_public_subnets
  vpc_id            = aws_vpc.demo.id
  availability_zone = var.lab_vpc.availability_zones[count.index]
  cidr_block        = cidrsubnet(aws_vpc.demo.cidr_block, 4, count.index)

  tags = {
    Name = "demo-public-${count.index + 1}"
  }
}

# Private Subnets
resource "aws_subnet" "private" {
  count             = local.number_of_private_subnets
  vpc_id            = aws_vpc.demo.id
  availability_zone = var.lab_vpc.availability_zones[count.index]
  cidr_block        = cidrsubnet(aws_vpc.demo.cidr_block, 4, count.index + local.number_of_public_subnets)

  tags = {
    Name = "demo-private-${count.index + 1}"
  }
}

# Elastic IPs for NAT Gateways
resource "aws_eip" "nat_eip" {
  count  = local.number_of_public_subnets
  domain = "vpc"

  tags = {
    Name = "demo-nat-eip-${count.index + 1}"
  }
}

# NAT Gateways (one per AZ)
resource "aws_nat_gateway" "nat" {
  count         = local.number_of_public_subnets
  allocation_id = aws_eip.nat_eip[count.index].id
  subnet_id     = aws_subnet.public[count.index].id
  depends_on    = [aws_internet_gateway.demo_igw]

  tags = {
    Name = "demo-nat-${count.index + 1}"
  }
}

# Public Route Table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.demo.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.demo_igw.id
  }

  tags = {
    Name = "demo-public-rt"
  }
}

# Associate Public Subnets with Public Route Table
resource "aws_route_table_association" "public" {
  count          = local.number_of_public_subnets
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# Private Route Tables
resource "aws_route_table" "private" {
  count  = local.number_of_private_subnets
  vpc_id = aws_vpc.demo.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat[count.index].id
  }

  tags = {
    Name = "demo-private-rt-${count.index + 1}"
  }
}

# Associate Private Subnets with Private Route Tables
resource "aws_route_table_association" "private" {
  count          = local.number_of_private_subnets
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private[count.index].id
}
