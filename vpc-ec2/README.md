# Multi-VPC Transit Gateway Infrastructure

This Terraform configuration creates a complete multi-VPC infrastructure with Transit Gateway connectivity on AWS.

## Architecture Overview

- **3 VPCs** with unique CIDR blocks (10.1.0.0/16, 10.2.0.0/16, 10.3.0.0/16)
- **Public and Private Subnets** in each VPC across different Availability Zones
- **Web Servers** deployed in private subnets with Apache HTTP server
- **Bastion Hosts** in public subnets for secure SSH access
- **Transit Gateway** for inter-VPC connectivity
- **Security Groups** configured to allow ping (ICMP) and web traffic
- **NAT Gateways** for outbound internet access from private subnets

## Prerequisites

1. **AWS Account** with appropriate permissions
2. **AWS CLI** configured with credentials
3. **Terraform** installed (version >= 1.0)
4. **AWS Key Pair** created in your target region

## Deployment Steps

### 1. Clone and Navigate
```bash
cd /Users/terrelljackson/Documents/Terraform-in-30days/Expressions-And-Functions/vpc-ec2
```

### 2. Create AWS Key Pair (if not already created)
```bash
# Using AWS CLI
aws ec2 create-key-pair --key-name my-key-pair --query 'KeyMaterial' --output text > my-key-pair.pem
chmod 400 my-key-pair.pem

# Or create through AWS Console and download the .pem file
```

### 3. Update Configuration
Edit `terraform.tfvars` to match your environment:
```hcl
# Update these values as needed
aws_region = "us-east-1"  # Change to your preferred region
key_pair_name = "my-key-pair"  # Use your actual key pair name
```

### 4. Initialize and Deploy
```bash
# Initialize Terraform
terraform init

# Review the plan
terraform plan

# Deploy the infrastructure
terraform apply
```

### 5. Verify Deployment
After deployment, Terraform will output important information including:
- VPC IDs and CIDR blocks
- Instance IPs (private for web servers, public for bastions)
- Transit Gateway ID
- Connection commands for testing

## Testing Connectivity

### SSH Access to Bastion Hosts
```bash
# Connect to bastion in VPC 1
ssh -i my-key-pair.pem ec2-user@<bastion-public-ip>

# From bastion, connect to web server in private subnet
ssh ec2-user@<web-server-private-ip>
```

### Test Ping Between VPCs
```bash
# From any web server, ping web servers in other VPCs
ping <other-vpc-web-server-ip>
```

### Test Web Server Access
```bash
# Access web server from bastion or other instances
curl http://<web-server-private-ip>
```

## File Structure

- `providers.tf` - AWS provider configuration
- `variables.tf` - Variable definitions
- `terraform.tfvars` - Variable values
- `vpc.tf` - VPC, subnets, and networking components
- `security-groups.tf` - Security group rules
- `ec2.tf` - EC2 instances and user data
- `transit-gateway.tf` - Transit Gateway and routing
- `outputs.tf` - Output values for reference

## Security Features

- Web servers are in **private subnets** (no direct internet access)
- Bastion hosts provide **secure SSH access**
- Security groups allow **ICMP (ping)** between VPCs
- **HTTPS and HTTP** traffic allowed for web servers
- **NAT Gateways** provide controlled outbound internet access

## Cost Considerations

This infrastructure includes the following AWS resources that incur charges:
- EC2 instances (6 total: 3 web servers + 3 bastions)
- NAT Gateways (3 total)
- Transit Gateway
- Elastic IPs
- Data transfer charges

## Cleanup

To destroy the infrastructure:
```bash
terraform destroy
```

## Customization

You can modify the following in `terraform.tfvars`:
- Number of VPCs (`vpc_count`)
- VPC CIDR blocks (`vpc_cidrs`)
- Instance types (`instance_type`)
- AWS region and availability zones
- VPC names

## Troubleshooting

1. **Key Pair Issues**: Ensure the key pair exists in your target AWS region
2. **Permissions**: Verify your AWS credentials have necessary EC2, VPC, and Transit Gateway permissions
3. **Region Availability**: Check that your chosen region supports all required services
4. **CIDR Conflicts**: Ensure VPC CIDRs don't conflict with existing networks

## Notes

- Web servers automatically install Apache and create a status page
- All instances are configured to respond to ping
- Transit Gateway enables full mesh connectivity between all VPCs
- Routes are automatically configured for inter-VPC communication