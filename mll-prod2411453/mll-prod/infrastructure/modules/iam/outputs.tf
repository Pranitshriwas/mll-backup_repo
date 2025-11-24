output "ecs_instance_role_name" {
  description = "IAM role for ECS EC2 instances"
  value       = aws_iam_role.ecs_instance_role.name
}

output "ecs_instance_profile_name" {
  description = "Instance profile for ECS EC2 instances"
  value       = aws_iam_instance_profile.ecs_instance_profile.name
}

output "ecs_task_execution_role_arn" {
  description = "Task execution IAM role ARN"
  value       = aws_iam_role.ecs_task_execution_role.arn
}

output "ecs_autoscaling_role_arn" {
  description = "Autoscaling IAM role ARN"
  value       = aws_iam_role.ecs_autoscaling_role.arn
}
