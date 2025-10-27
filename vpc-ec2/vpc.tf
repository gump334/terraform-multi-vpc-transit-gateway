# Data source to get available AZs
data "aws_availability_zones" "available" {
  state = "available"
}

# Create VPCs
resource "aws_vpc" "main" {
  count = var.vpc_count

  cidr_block           = var.vpc_cidrs[count.index]
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = merge(local.common_tags, {
    Name = var.vpc_names[count.index]
  })
}

# Create Internet Gateways for each VPC
resource "aws_internet_gateway" "main" {
  count = var.vpc_count

  vpc_id = aws_vpc.main[count.index].id

  tags = merge(local.common_tags, {
    Name = "${var.vpc_names[count.index]}-igw"
  })
}

# Create public subnets
resource "aws_subnet" "public" {
  count = var.vpc_count

  vpc_id                  = aws_vpc.main[count.index].id
  cidr_block              = cidrsubnet(var.vpc_cidrs[count.index], 8, 1)
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true

  tags = merge(local.common_tags, {
    Name = "${var.vpc_names[count.index]}-public-subnet"
    Type = "Public"
  })
}

# Create private subnets
resource "aws_subnet" "private" {
  count = var.vpc_count

  vpc_id            = aws_vpc.main[count.index].id
  cidr_block        = cidrsubnet(var.vpc_cidrs[count.index], 8, 2)
  availability_zone = var.availability_zones[count.index]

  tags = merge(local.common_tags, {
    Name = "${var.vpc_names[count.index]}-private-subnet"
    Type = "Private"
  })
}

# Create Elastic IPs for NAT Gateways
resource "aws_eip" "nat" {
  count = var.vpc_count

  domain = "vpc"
  depends_on = [aws_internet_gateway.main]

  tags = merge(local.common_tags, {
    Name = "${var.vpc_names[count.index]}-nat-eip"
  })
}

# Create NAT Gateways
resource "aws_nat_gateway" "main" {
  count = var.vpc_count

  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = aws_subnet.public[count.index].id

  tags = merge(local.common_tags, {
    Name = "${var.vpc_names[count.index]}-nat-gateway"
  })

  depends_on = [aws_internet_gateway.main]
}

# Create route tables for public subnets
resource "aws_route_table" "public" {
  count = var.vpc_count

  vpc_id = aws_vpc.main[count.index].id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main[count.index].id
  }

  tags = merge(local.common_tags, {
    Name = "${var.vpc_names[count.index]}-public-rt"
  })
}

# Create route tables for private subnets
resource "aws_route_table" "private" {
  count = var.vpc_count

  vpc_id = aws_vpc.main[count.index].id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main[count.index].id
  }

  tags = merge(local.common_tags, {
    Name = "${var.vpc_names[count.index]}-private-rt"
  })
}

# Associate public subnets with public route tables
resource "aws_route_table_association" "public" {
  count = var.vpc_count

  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public[count.index].id
}

# Associate private subnets with private route tables
resource "aws_route_table_association" "private" {
  count = var.vpc_count

  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private[count.index].id
}