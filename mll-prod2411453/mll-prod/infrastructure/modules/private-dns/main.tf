resource "aws_route53_zone" "private" {
  name = var.domain_name
  vpc {
    vpc_id = var.vpc_id
  }
  comment = "Private zone for backend services"
}

resource "aws_route53_record" "internal_alb" {
  zone_id = aws_route53_zone.private.zone_id
  name    = var.backend_domain_name
  type    = "A"

  alias {
    name                   = var.alb_dns_name
    zone_id                = var.alb_zone_id
    evaluate_target_health = false
  }
}
