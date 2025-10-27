variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-west-2"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "vpc_count" {
  description = "Number of VPCs to create"
  type        = number
  default     = 3
}

variable "vpc_cidrs" {
  description = "CIDR blocks for the VPCs"
  type        = list(string)
  default     = ["10.1.0.0/16", "10.2.0.0/16", "10.3.0.0/16"]
}

variable "availability_zones" {
  description = "Availability zones to use"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b", "us-east-1c"]
}

variable "instance_type" {
  description = "EC2 instance type for web servers"
  type        = string
  default     = "t3.micro"
}

variable "key_pair_name" {
  description = "AWS Key Pair name for EC2 instances"
  type        = string
  default     = "my-key-pair"
}

variable "vpc_names" {
  description = "Names for the VPCs"
  type        = list(string)
  default     = ["vpc-web-1", "vpc-web-2", "vpc-web-3"]
}

variable "username" {
  description = "Username for resource tagging"
  type        = string
  default     = "Terrell"
}