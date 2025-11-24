resource "aws_lb" "this" {
  name               = "${var.name_prefix}-alb"
  load_balancer_type = "application"
  security_groups    = [var.alb_sg_id]
  subnets            = var.public_subnets

  enable_deletion_protection = false

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-alb"
  })
}

# ───────────────────────────────
# Target Groups — one per service
# ───────────────────────────────
resource "aws_lb_target_group" "tg" {
  for_each = var.services

  name        = "${var.name_prefix}-${each.key}-tg"
  port        = each.value.port
  protocol    = "HTTP"
  target_type = "instance"
  vpc_id      = var.vpc_id

  health_check {
    path                = each.value.health_check
    protocol            = "HTTP"
    interval            = 15
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = merge(var.tags, { Service = each.key })
}

# ───────────────────────────────
# Listener 80 → Redirect to HTTPS
# ───────────────────────────────
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"
    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

# ───────────────────────────────
# Listener 443 (HTTPS)
# ───────────────────────────────
resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.this.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"
  certificate_arn   = var.certificate_arn

  # Default is frontend TG
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg["admin-app"].arn
  }
}

# ───────────────────────────────
# Path Based + Host Based Routing
# ───────────────────────────────
resource "aws_lb_listener_rule" "https_rules" {
  for_each = var.services

  listener_arn = aws_lb_listener.https.arn
  priority     = each.value.priority

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg[each.key].arn
  }

  # host header → your domain.com
  condition {
    host_header {
      values = [var.domain_name]
    }
  }

  # path based
  condition {
    path_pattern {
      values = [each.value.path]
    }
  }
}
