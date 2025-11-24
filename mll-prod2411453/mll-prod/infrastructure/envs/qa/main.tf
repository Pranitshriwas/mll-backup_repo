locals {
  name_prefix = "${var.project_name}-${var.env}"
}

# ------------------------
# VPC
# ------------------------
module "vpc" {
  source = "../../modules/vpc"

  name_prefix     = local.name_prefix
  vpc_cidr        = var.vpc_cidr
  public_subnets  = var.public_subnets
  private_subnets = var.private_subnets
  azs             = var.azs
  tags            = var.tags
}

# ------------------------
# SECURITY GROUPS
# ------------------------
module "security_groups" {
  source      = "../../modules/security-groups"
  name_prefix = local.name_prefix
  vpc_id      = module.vpc.vpc_id
  vpc_cidr    = var.vpc_cidr
  frontend_port = 3000
  backend_ports = [5000,5001,5002,5003,5004]
  allowed_ssh_cidrs = ["10.2.0.0/16"]   # optional
  tags = var.tags
}

# ------------------------
# IAM ROLES (ECS Instance Profile + Task Execution Role)
# ------------------------
module "iam" {
  source      = "../../modules/iam"
  name_prefix = local.name_prefix
  tags        = var.tags
}

########

module "private_dns" {
  source = "../../modules/private-dns"

  domain_name        = "mll.internal"
  backend_domain_name = "api.mll.internal"
  vpc_id             = module.vpc.vpc_id

  alb_dns_name = module.internal_alb.dns_name
  alb_zone_id  = module.internal_alb.zone_id
}




# ------------------------
# ECS CLUSTER + ASG + CAPACITY PROVIDER
# ------------------------

module "ecs_cluster" {
  source = "../../modules/ecs-cluster"

  name_prefix = local.name_prefix

  private_subnets          = module.vpc.private_subnets
  instance_security_groups = [module.security_groups.ecs_instance_sg_id]

  instance_profile_name = module.iam.ecs_instance_profile_name

  key_name       = var.key_name
  instance_type  = var.instance_type

  # MATCHES MODULE VARIABLES EXACTLY
  asg_min_size          = var.asg_min_size
  asg_desired_capacity  = var.asg_desired_capacity
  asg_max_size          = var.asg_max_size

  tags = var.tags
}




# ------------------------
# APPLICATION LOAD BALANCER + TARGET GROUPS + LISTENERS
# ------------------------
module "alb" {
  source = "../../modules/alb"

  name_prefix    = local.name_prefix
  vpc_id         = module.vpc.vpc_id
  public_subnets = module.vpc.public_subnets
  alb_sg_id      = module.security_groups.alb_sg_id

  certificate_arn = var.certificate_arn
  domain_name     = var.domain_name

  # Comes from services.tf
  services = local.services

  tags = var.tags
}

module "internal_alb" {
  source = "../../modules/internal-alb"

  name_prefix       = local.name_prefix
  vpc_id            = module.vpc.vpc_id
  private_subnets   = module.vpc.private_subnets
  internal_alb_sg_id = module.security_groups.internal_alb_sg_id

  backend_services = {
    for k, v in local.services :
    k => v if k != "admin-app"
  }

  tags = var.tags
}


# ------------------------
# ECS SERVICES (MULTIPLE MICROSERVICES)
# ------------------------
module "services" {
  for_each = local.services
  source   = "../../modules/ecs-service"

  name_prefix  = local.name_prefix
  service_name = each.value.service_name

  cluster_name           = module.ecs_cluster.ecs_cluster_name
  capacity_provider_name = module.ecs_cluster.capacity_provider_name

  container_name = each.value.service_name
  container_port = each.value.port
  image          = each.value.image

  cpu           = var.cpu
  memory        = var.memory
  desired_count = var.desired_count

  execution_role_arn = module.iam.ecs_task_execution_role_arn
  task_role_arn      = module.iam.ecs_task_execution_role_arn

  target_group_arn = module.alb.target_groups[each.key]

  aws_region = var.aws_region
  tags       = var.tags
}
