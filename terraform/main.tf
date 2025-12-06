module "network" {
  source = "./modules/network"

  vpc_cidr             = var.vpc_cidr
  aws_region           = var.aws_region
  public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnet_cidrs = ["10.0.11.0/24", "10.0.12.0/24"]
}

module "security" {
  source   = "./modules/security"
  vpc_id   = module.network.vpc_id
  vpc_cidr = var.vpc_cidr
}

module "alb" {
  source = "./modules/alb"

  vpc_id                 = module.network.vpc_id
  public_subnets         = module.network.public_subnets
  alb_security_group_id  = module.security.alb_security_group_id
}

module "compute" {
  source = "./modules/compute"

  vpc_id                = module.network.vpc_id
  private_subnets        = module.network.private_subnets
  app_security_group_id = module.security.app_security_group_id
  db_security_group_id  = module.security.db_security_group_id
}
