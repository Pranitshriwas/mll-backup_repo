terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# -------------------------
# Public ALB security group
# -------------------------
resource "aws_security_group" "alb_public" {
  name        = "${var.name_prefix}-alb-public-sg"
  description = "Public ALB SG (HTTP/HTTPS from Internet)"
  vpc_id      = var.vpc_id

  # Allow HTTP from internet
  ingress {
    description = "HTTP from internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow HTTPS from internet
  ingress {
    description = "HTTPS from internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow all outbound (ALB needs to reach targets and health endpoints)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, { Name = "${var.name_prefix}-alb-public-sg" })
}

# -------------------------
# Internal ALB security group
# -------------------------
resource "aws_security_group" "alb_internal" {
  name        = "${var.name_prefix}-alb-internal-sg"
  description = "Internal ALB SG (only reachable from frontend / allowed clients)"
  vpc_id      = var.vpc_id

  # by default allow no public ingress; we'll add rules below via security_group_rule resources
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, { Name = "${var.name_prefix}-alb-internal-sg" })
}

# -------------------------
# Frontend App security group
# (attached to admin-app tasks or targets)
# -------------------------
resource "aws_security_group" "frontend" {
  name        = "${var.name_prefix}-frontend-sg"
  description = "Security group for frontend (admin-app) tasks"
  vpc_id      = var.vpc_id

  # Allow traffic from public ALB SG on app port
  ingress {
    from_port       = var.frontend_port
    to_port         = var.frontend_port
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_public.id]
    description     = "Allow public ALB to frontend"
  }

  # Allow outbound to internal ALB
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, { Name = "${var.name_prefix}-frontend-sg" })
}

# -------------------------
# ECS instances security group (for EC2-backed tasks)
# -------------------------
resource "aws_security_group" "ecs_instances" {
  name        = "${var.name_prefix}-ecs-instance-sg"
  description = "Security group for ECS EC2 instances (ENIs) - allows ALB to reach instance ports"
  vpc_id      = var.vpc_id

  # Allow inbound from public ALB on frontend port (if instances host frontend)
  ingress {
    from_port       = var.frontend_port
    to_port         = var.frontend_port
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_public.id]
    description     = "Allow public ALB to frontend on instance"
  }

  # Allow inbound from internal ALB on backend ports
  dynamic "ingress" {
    for_each = toset(var.backend_ports)
    content {
      description = "Allow internal ALB to backend port ${ingress.value}"
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      security_groups = [aws_security_group.alb_internal.id]
    }
  }

  # (optional) allow SSH from admin CIDRs
  dynamic "ingress" {
    for_each = length(var.allowed_ssh_cidrs) > 0 ? var.allowed_ssh_cidrs : []
    content {
      description = "SSH from admin CIDRs"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, { Name = "${var.name_prefix}-ecs-instance-sg" })
}

# -------------------------
# Backend security group (for tasks / instances to be targeted by internal ALB)
# This is optional if you are using instance target_type (ALB targets instances),
# in which case the ecs_instances SG should allow ALB. If you use ip/fargate,
# you should attach this backend SG to the task ENI (Fargate).
# -------------------------
resource "aws_security_group" "backend" {
  name        = "${var.name_prefix}-backend-sg"
  description = "Security group for backend tasks (allow only internal ALB)"
  vpc_id      = var.vpc_id

  # Allow internal ALB to reach backend ports
  dynamic "ingress" {
    for_each = toset(var.backend_ports)
    content {
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      security_groups = [aws_security_group.alb_internal.id]
      description = "Allow internal ALB to backend port ${ingress.value}"
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, { Name = "${var.name_prefix}-backend-sg" })
}

# -------------------------
# Additional helper rules (if you want frontend to call internal ALB via SG)
#  - allow frontend SG outbound already allowed
#  - allow internal ALB to accept traffic from frontend (if needed)
# -------------------------
resource "aws_security_group_rule" "alb_internal_allow_frontend" {
  type                     = "ingress"
  security_group_id        = aws_security_group.alb_internal.id
  from_port                = 80
  to_port                  = 80
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.frontend.id
  description              = "Allow frontend tasks to call internal ALB (HTTP)"
}

# (Optional) if admin-app needs to call internal ALB on HTTPS (443)
resource "aws_security_group_rule" "alb_internal_allow_frontend_https" {
  count = var.frontend_calls_internal_https ? 1 : 0

  type                     = "ingress"
  security_group_id        = aws_security_group.alb_internal.id
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.frontend.id
  description              = "Allow frontend tasks to call internal ALB (HTTPS)"
}
