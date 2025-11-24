terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# -----------------------------------------------------------------------------
# ECS Cluster
# -----------------------------------------------------------------------------
resource "aws_ecs_cluster" "this" {
  name = "${var.name_prefix}-ecs-cluster"

  setting {
    name  = "containerInsights"
    value = var.enable_container_insights ? "enabled" : "disabled"
  }

  tags = merge(var.tags, { Name = "${var.name_prefix}-ecs-cluster" })
}

# -----------------------------------------------------------------------------
# CloudWatch log group (for agent/system logs)
# -----------------------------------------------------------------------------
resource "aws_cloudwatch_log_group" "ecs" {
  name              = "/ecs/${var.name_prefix}"
  retention_in_days = var.log_retention_days
  tags              = var.tags
}

# -----------------------------------------------------------------------------
# AMI data (use SSM param for ECS-optimized AMI by default)
# -----------------------------------------------------------------------------
data "aws_ssm_parameter" "ecs_ami" {
  name = var.ssm_ami_parameter_name
}

# -----------------------------------------------------------------------------
# Launch Template
# -----------------------------------------------------------------------------
resource "aws_launch_template" "ecs" {
  name_prefix   = "${var.name_prefix}-lt-"
  image_id      = data.aws_ssm_parameter.ecs_ami.value
  instance_type = var.instance_type
  key_name      = var.key_name

  iam_instance_profile {
    name = var.instance_profile_name
  }

  network_interfaces {
    associate_public_ip_address = false
    security_groups             = var.instance_security_groups
  }

  user_data = base64encode(templatefile("${path.module}/userdata.sh.tpl", {
    ecs_cluster_name = aws_ecs_cluster.this.name,
  }))

  tag_specifications {
    resource_type = "instance"
    tags = merge(var.tags, {
      Name = "${var.name_prefix}-ecs-instance"
    })
  }

  lifecycle {
    create_before_destroy = true
  }
}

# -----------------------------------------------------------------------------
# Auto Scaling Group
# -----------------------------------------------------------------------------
resource "aws_autoscaling_group" "ecs_asg" {
  name                      = "${var.name_prefix}-ecs-asg"
  desired_capacity          = var.asg_desired_capacity
  min_size                  = var.asg_min_size
  max_size                  = var.asg_max_size
  vpc_zone_identifier       = var.private_subnets
  launch_template {
    id      = aws_launch_template.ecs.id
    version = "$Latest"
  }

  health_check_type    = "EC2"
  termination_policies = ["OldestInstance"]
  force_delete         = true

  tag {
    key                 = "Name"
    value               = "${var.name_prefix}-ecs-instance"
    propagate_at_launch = true
  }

  lifecycle {
    ignore_changes = [desired_capacity]
  }

  # optional target groups (if you passed any)
  target_group_arns = var.asg_target_group_arns

}

# -----------------------------------------------------------------------------
# ECS Capacity Provider
# -----------------------------------------------------------------------------
resource "aws_ecs_capacity_provider" "ecs_cp" {
  name = "${var.name_prefix}-capacity-provider"

  auto_scaling_group_provider {
    auto_scaling_group_arn         = aws_autoscaling_group.ecs_asg.arn
    managed_termination_protection = var.managed_termination_protection ? "ENABLED" : "DISABLED"

    managed_scaling {
      status                    = var.managed_scaling_enabled ? "ENABLED" : "DISABLED"
      target_capacity           = var.managed_target_capacity
      minimum_scaling_step_size = var.managed_min_step
      maximum_scaling_step_size = var.managed_max_step
    }
  }

  tags = var.tags
}

# -----------------------------------------------------------------------------
# Associate Capacity Provider with Cluster
# -----------------------------------------------------------------------------
resource "aws_ecs_cluster_capacity_providers" "assoc" {
  cluster_name = aws_ecs_cluster.this.name
  capacity_providers = [aws_ecs_capacity_provider.ecs_cp.name]

  default_capacity_provider_strategy {
    capacity_provider = aws_ecs_capacity_provider.ecs_cp.name
    weight            = 1
    base              = 1
  }
}
