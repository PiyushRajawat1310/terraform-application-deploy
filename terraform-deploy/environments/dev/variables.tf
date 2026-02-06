variable "aws_region" {
  description = "AWS region for the environment"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
}

variable "public_subnets" {
  description = "Public subnet CIDR blocks"
  type        = list(string)
}

variable "private_subnets" {
  description = "Private subnet CIDR blocks"
  type        = list(string)
}

variable "environment" {
  description = "Environment name (dev/prod)"
}

variable "instance_type" {
  description = "EC2 instance type"
}

variable "key_name" {
  description = "EC2 key pair name"
}


