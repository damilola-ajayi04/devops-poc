output "vpc_id" {
  value = module.network.vpc_id
}

output "public_subnets" {
  value = module.network.public_subnets
}

output "private_subnets" {
  value = module.network.private_subnets
}

output "alb_security_group" {
  value = module.security.alb_security_group_id
}

output "app_security_group" {
  value = module.security.app_security_group_id
}

output "db_security_group" {
  value = module.security.db_security_group_id
}

output "alb_dns_name" {
  value = module.alb.alb_dns_name
}

output "app_instance_id" {
  value = module.compute.app_instance_id
}

output "db_instance_id" {
  value = module.compute.db_instance_id
}
