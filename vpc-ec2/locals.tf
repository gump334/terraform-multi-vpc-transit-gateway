# Common tags to be applied to all resources
locals {
  common_tags = {
    Environment = var.environment
    Project     = "Multi-VPC-Transit-Gateway"
    ManagedBy   = "Terraform"
    Username    = var.username
  }
}