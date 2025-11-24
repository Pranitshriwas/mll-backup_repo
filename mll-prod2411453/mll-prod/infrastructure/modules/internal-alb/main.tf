resource "aws_lb" "internal" {
  name               = "${var.name_prefix}-internal-alb"
  internal           = true
  load_balancer_type = "application"

  security_groups    = [var.internal_alb_sg_id]
  subnets            = var.private_subnets

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-internal-alb"
  })
}

# --------------------------
# TARGET GROUPS FOR BACKEND
# --------------------------
resource "aws_lb_target_group" "tg" {
  for_each = var.backend_services

  name        = "${var.name_prefix}-${each.key}-tg"
  port        = each.value.port
  protocol    = "HTTP"
  target_type = "instance"
  vpc_id      = var.vpc_id

  health_check {
    path                = each.value.health_check
    protocol            = "HTTP"
    interval            = 10
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = merge(var.tags, { Service = each.key })
}

# --------------------------
# HTTPS LISTENER
# --------------------------
resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.internal.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "forward"
    target_group_arn = aws_lb_target_group.tg["master"].arn
  }
}

# --------------------------
# PATH BASED ROUTING
# --------------------------
resource "aws_lb_listener_rule" "routing" {
  for_each = var.backend_services

  listener_arn = aws_lb_listener.https.arn
  priority     = each.value.priority

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg[each.key].arn
  }

  condition {
    path_pattern {
      values = [each.value.path]
    }
  }
}
