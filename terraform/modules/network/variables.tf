variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "CIDRs for public (DMZ) subnets"
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "CIDRs for private (CDE) subnets"
}

variable "aws_region" {
  type        = string
  description = "AWS region"
}
