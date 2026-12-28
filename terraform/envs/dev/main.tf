locals {
  project_name = "3tier-app"
  environment  = "dev"
}

module "vpc" {
  source = "../../modules/vpc"

  project_name = local.project_name
  environment  = local.environment
}

module "compute" {
  source = "../../modules/compute"

  project_name      = local.project_name
  environment       = local.environment
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
}

module "rds" {
  source = "../../modules/rds"

  project_name          = local.project_name
  environment           = local.environment
  vpc_id                = module.vpc.vpc_id
  private_subnet_ids    = module.vpc.private_subnet_ids
  app_security_group_id = module.compute.ec2_security_group_id
}

module "monitoring" {
  source = "../../modules/monitoring"

  project_name    = local.project_name
  environment     = local.environment
  ec2_instance_id = module.compute.ec2_instance_id
  alb_arn_suffix  = module.compute.alb_arn_suffix
  db_instance_id  = module.rds.db_instance_id
}

module "github_oidc" {
  source = "../../modules/github_oidc"

  project_name       = local.project_name
  environment        = local.environment
  github_repo        = "rayyan-mustafa/3-Tier-app"
  ecr_repository_arn = module.compute.ecr_repository_arn
}
