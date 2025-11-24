output "alb_sg_id" {
  description = "Public ALB security group id"
  value       = aws_security_group.alb_public.id
}

output "alb_internal_sg_id" {
  description = "Internal ALB security group id"
  value       = aws_security_group.alb_internal.id
}

output "frontend_sg_id" {
  description = "Frontend (admin-app) SG id"
  value       = aws_security_group.frontend.id
}

output "ecs_instance_sg_id" {
  description = "ECS EC2 instance security group id"
  value       = aws_security_group.ecs_instances.id
}

output "backend_sg_id" {
  description = "Backend tasks SG id (use for Fargate tasks)"
  value       = aws_security_group.backend.id
}
