variable "name_prefix" {
  description = "Prefix for ECS resource names (eg mll-qa)"
  type        = string
}

variable "private_subnets" {
  description = "Private subnet IDs for ASG"
  type        = list(string)
}

variable "instance_profile_name" {
  description = "IAM instance profile name to attach to EC2 instances"
  type        = string
}

variable "instance_security_groups" {
  description = "List of SG IDs to attach to instance ENIs"
  type        = list(string)
}

variable "key_name" {
  description = "EC2 key pair name (optional)"
  type        = string
  default     = ""
}

variable "instance_type" {
  description = "EC2 instance type for ECS nodes"
  type        = string
  default     = "t3.medium"
}

variable "asg_min_size" {
  type    = number
  default = 1
}

variable "asg_max_size" {
  type    = number
  default = 3
}

variable "asg_desired_capacity" {
  type    = number
  default = 2
}

variable "asg_target_group_arns" {
  description = "Optional list of TG ARNs to attach to ASG"
  type        = list(string)
  default     = []
}

variable "managed_termination_protection" {
  description = "Enable managed termination protection on capacity provider"
  type        = bool
  default     = false
}

variable "managed_scaling_enabled" {
  description = "Enable ECS managed scaling"
  type        = bool
  default     = true
}

variable "managed_target_capacity" {
  description = "Target capacity percent for managed scaling"
  type        = number
  default     = 100
}

variable "managed_min_step" {
  type    = number
  default = 1
}

variable "managed_max_step" {
  type    = number
  default = 1000
}

variable "ssm_ami_parameter_name" {
  description = "SSM parameter name for ECS optimized AMI"
  type        = string
  default     = "/aws/service/ecs/optimized-ami/amazon-linux-2/recommended/image_id"
}

variable "enable_container_insights" {
  description = "Enable ContainerInsights on cluster"
  type        = bool
  default     = true
}

variable "log_retention_days" {
  type    = number
  default = 30
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
  default     = {}
}
