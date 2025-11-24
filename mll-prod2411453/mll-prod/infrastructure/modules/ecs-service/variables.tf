variable "name_prefix" {
  description = "Prefix for ECS service resources (e.g. mll-qa)"
  type        = string
}

variable "service_name" {
  description = "Logical service name (key from for_each)"
  type        = string
}

variable "cluster_name" {
  description = "ECS cluster name"
  type        = string
}

variable "capacity_provider_name" {
  description = "ECS capacity provider name"
  type        = string
}

variable "container_name" {
  description = "Container name in the task definition"
  type        = string
}

variable "container_port" {
  description = "Container port to expose"
  type        = number
}

variable "image" {
  description = "Container image URI"
  type        = string
}

variable "desired_count" {
  description = "Desired number of tasks"
  type        = number
  default     = 1
}

variable "cpu" {
  description = "Task CPU units"
  type        = number
  default     = 256
}

variable "memory" {
  description = "Task memory (MB)"
  type        = number
  default     = 512
}

variable "execution_role_arn" {
  description = "IAM role ARN for ECS task execution"
  type        = string
}

variable "task_role_arn" {
  description = "IAM role ARN for ECS task"
  type        = string
}

variable "target_group_arn" {
  description = "ALB target group ARN (optional)"
  type        = string
  default     = ""
}

variable "health_check_grace_seconds" {
  description = "Service health check grace period"
  type        = number
  default     = 30
}

variable "environment" {
  description = "Environment variables for the container"
  type = list(object({
    name  = string
    value = string
  }))
  default = []
}

variable "aws_region" {
  description = "AWS region (for logs)"
  type        = string
}

variable "log_retention_days" {
  description = "Retention days for CloudWatch logs"
  type        = number
  default     = 30
}

variable "tags" {
  description = "Tags applied to all resources"
  type        = map(string)
  default     = {}
}
