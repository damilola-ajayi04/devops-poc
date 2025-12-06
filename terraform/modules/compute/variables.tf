variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "private_subnets" {
  type        = list(string)
  description = "Private subnet IDs"
}

variable "app_security_group_id" {
  type        = string
  description = "Security group for application"
}

variable "db_security_group_id" {
  type        = string
  description = "Security group for database"
}
