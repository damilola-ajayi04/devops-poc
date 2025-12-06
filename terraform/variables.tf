variable "aws_region" {
  default = "eu-west-2"
}

variable "vpc_cidr" {
  default = "10.0.0.0/16"
}

variable "allowed_ips" {
  description = "Finite list of IPs allowed to access ALB"
  type        = list(string)
}
