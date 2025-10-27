# VPC Information
output "vpc_ids" {
  description = "IDs of the created VPCs"
  value       = aws_vpc.main[*].id
}

output "vpc_cidrs" {
  description = "CIDR blocks of the created VPCs"
  value       = aws_vpc.main[*].cidr_block
}

output "vpc_names" {
  description = "Names of the created VPCs"
  value       = var.vpc_names
}

# Subnet Information
output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = aws_subnet.private[*].id
}

output "public_subnet_cidrs" {
  description = "CIDR blocks of the public subnets"
  value       = aws_subnet.public[*].cidr_block
}

output "private_subnet_cidrs" {
  description = "CIDR blocks of the private subnets"
  value       = aws_subnet.private[*].cidr_block
}

# EC2 Instance Information
output "web_server_private_ips" {
  description = "Private IP addresses of web servers"
  value       = aws_instance.web_server[*].private_ip
}

output "web_server_instance_ids" {
  description = "Instance IDs of web servers"
  value       = aws_instance.web_server[*].id
}

output "bastion_public_ips" {
  description = "Public IP addresses of bastion hosts"
  value       = aws_instance.bastion[*].public_ip
}

output "bastion_instance_ids" {
  description = "Instance IDs of bastion hosts"
  value       = aws_instance.bastion[*].id
}

# Transit Gateway Information
output "transit_gateway_id" {
  description = "ID of the Transit Gateway"
  value       = aws_ec2_transit_gateway.main.id
}

output "transit_gateway_attachment_ids" {
  description = "IDs of the Transit Gateway VPC attachments"
  value       = aws_ec2_transit_gateway_vpc_attachment.main[*].id
}

output "transit_gateway_association_default_route_table_id" {
  description = "ID of the default Transit Gateway route table (association)"
  value       = aws_ec2_transit_gateway.main.association_default_route_table_id
}

# Security Group Information
output "web_server_security_group_ids" {
  description = "IDs of the web server security groups"
  value       = aws_security_group.web_server[*].id
}

output "bastion_security_group_ids" {
  description = "IDs of the bastion security groups"
  value       = aws_security_group.bastion[*].id
}

# Connection Information
output "connection_info" {
  description = "Information for connecting to the infrastructure"
  value = {
    for i in range(var.vpc_count) : var.vpc_names[i] => {
      vpc_id              = aws_vpc.main[i].id
      vpc_cidr           = aws_vpc.main[i].cidr_block
      public_subnet_id   = aws_subnet.public[i].id
      private_subnet_id  = aws_subnet.private[i].id
      web_server_private_ip = aws_instance.web_server[i].private_ip
      bastion_public_ip  = aws_instance.bastion[i].public_ip
      availability_zone  = var.availability_zones[i]
    }
  }
}

# Testing Commands
output "testing_commands" {
  description = "Commands for testing connectivity"
  value = {
    ssh_to_bastion = [
      for i in range(var.vpc_count) : 
      "ssh -i ${var.key_pair_name}.pem ec2-user@${aws_instance.bastion[i].public_ip}"
    ]
    ping_between_vpcs = [
      for i in range(var.vpc_count) : [
        for j in range(var.vpc_count) :
        "ping ${aws_instance.web_server[j].private_ip}  # From ${var.vpc_names[i]} to ${var.vpc_names[j]}"
        if i != j
      ]
    ]
    web_server_access = [
      for i in range(var.vpc_count) :
      "curl http://${aws_instance.web_server[i].private_ip}  # Access ${var.vpc_names[i]} web server"
    ]
  }
}