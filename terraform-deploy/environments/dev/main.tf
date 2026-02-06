module "vpc" {
  source          = "../../modules/vpc"
  vpc_cidr        = var.vpc_cidr
  public_subnets  = var.public_subnets
  private_subnets = var.private_subnets
  environment     = var.environment
}

module "security" {
  source = "../../modules/security"
  vpc_id = module.vpc.vpc_id
}

module "compute" {
  source        = "../../modules/compute"
  subnet_id     = module.vpc.private_subnets[0]
  sg_id         = module.security.ec2_sg
  instance_type = var.instance_type
  key_name      = var.key_name
}

module "alb" {
  source       = "../../modules/alb"
  vpc_id       = module.vpc.vpc_id
  subnets      = module.vpc.public_subnets
  alb_sg       = module.security.alb_sg
  instance_id  = module.compute.instance_id
}

