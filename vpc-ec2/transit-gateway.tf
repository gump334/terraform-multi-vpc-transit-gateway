# Create Transit Gateway
resource "aws_ec2_transit_gateway" "main" {
  description                     = "Multi-VPC Transit Gateway"
  default_route_table_association = "enable"
  default_route_table_propagation = "enable"
  dns_support                     = "enable"
  vpn_ecmp_support               = "enable"

  tags = merge(local.common_tags, {
    Name = "multi-vpc-tgw"
  })
}

# Create Transit Gateway VPC attachments
resource "aws_ec2_transit_gateway_vpc_attachment" "main" {
  count = var.vpc_count

  subnet_ids         = [aws_subnet.private[count.index].id]
  transit_gateway_id = aws_ec2_transit_gateway.main.id
  vpc_id             = aws_vpc.main[count.index].id

  tags = merge(local.common_tags, {
    Name = "${var.vpc_names[count.index]}-tgw-attachment"
  })
}

# Create routes in private route tables to other VPCs via Transit Gateway
resource "aws_route" "private_to_tgw" {
  count = var.vpc_count * (var.vpc_count - 1)

  route_table_id         = aws_route_table.private[floor(count.index / (var.vpc_count - 1))].id
  destination_cidr_block = var.vpc_cidrs[count.index % (var.vpc_count - 1) >= floor(count.index / (var.vpc_count - 1)) ? (count.index % (var.vpc_count - 1)) + 1 : count.index % (var.vpc_count - 1)]
  transit_gateway_id     = aws_ec2_transit_gateway.main.id

  depends_on = [aws_ec2_transit_gateway_vpc_attachment.main]
}

# Transit Gateway Route Table (using default)
# The default route table automatically propagates routes from all attachments
# This provides full mesh connectivity between all VPCs automatically