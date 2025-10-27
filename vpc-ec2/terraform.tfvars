# AWS Configuration
aws_region = "us-east-1"
environment = "dev"
username = "Terrell"

# VPC Configuration
vpc_count = 3
vpc_cidrs = ["10.1.0.0/16", "10.2.0.0/16", "10.3.0.0/16"]
vpc_names = ["vpc-web-1", "vpc-web-2", "vpc-web-3"]

# Availability Zones (adjust based on your region)
availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]

# EC2 Configuration
instance_type = "t3.micro"

# IMPORTANT: Replace with your actual key pair name
# You need to create this key pair in the AWS Console first
key_pair_name = "my-key-pair"