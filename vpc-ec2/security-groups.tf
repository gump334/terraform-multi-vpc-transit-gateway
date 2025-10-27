# Security group for web servers
resource "aws_security_group" "web_server" {
  count = var.vpc_count

  name_prefix = "${var.vpc_names[count.index]}-web-server-"
  vpc_id      = aws_vpc.main[count.index].id
  description = "Security group for web servers in ${var.vpc_names[count.index]}"

  # HTTP access
  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTPS access
  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # SSH access from VPC CIDR
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.main[count.index].cidr_block]
  }

  # ICMP (ping) from all VPCs for inter-VPC connectivity
  ingress {
    description = "ICMP from all VPCs"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = var.vpc_cidrs
  }

  # Outbound internet access
  egress {
    description = "All outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, {
    Name = "${var.vpc_names[count.index]}-web-server-sg"
  })

  lifecycle {
    create_before_destroy = true
  }
}

# Security group for bastion hosts (optional, for SSH access)
resource "aws_security_group" "bastion" {
  count = var.vpc_count

  name_prefix = "${var.vpc_names[count.index]}-bastion-"
  vpc_id      = aws_vpc.main[count.index].id
  description = "Security group for bastion hosts in ${var.vpc_names[count.index]}"

  # SSH access from internet
  ingress {
    description = "SSH from internet"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # ICMP (ping) 
  ingress {
    description = "ICMP"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Outbound internet access
  egress {
    description = "All outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, {
    Name = "${var.vpc_names[count.index]}-bastion-sg"
  })

  lifecycle {
    create_before_destroy = true
  }
}