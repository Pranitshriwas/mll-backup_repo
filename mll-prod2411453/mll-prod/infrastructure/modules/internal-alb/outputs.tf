output "dns_name" {
  value = aws_lb.internal.dns_name
}

output "zone_id" {
  value = aws_lb.internal.zone_id
}

output "target_groups" {
  value = {
    for s, tg in aws_lb_target_group.tg : s => tg.arn
  }
}
