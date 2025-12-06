variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "public_subnets" {
  type        = list(string)
  description = "Public (DMZ) subnet IDs"
}

variable "alb_security_group_id" {
  type        = string
  description = "Security Group ID for the ALB"
}
