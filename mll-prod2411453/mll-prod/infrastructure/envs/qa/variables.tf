variable "aws_region" {}
variable "env" {}
variable "project_name" {}
variable "vpc_cidr" {}
variable "public_subnets" {}
variable "private_subnets" {}
variable "azs" {}
variable "tags" { type = map(string) }


variable "key_name" {
  description = "EC2 key pair name"
  type        = string
  default     = "mll-qa-key"
}

variable "instance_type" {
  description = "EC2 instance type for ECS cluster"
  type        = string
  default     = "t3.medium"
}




variable "asg_min_size" {
  type    = number
  default = 1
}

variable "asg_desired_capacity" {
  type    = number
  default = 1
}

variable "asg_max_size" {
  type    = number
  default = 2
}


variable "cpu" {
  type    = number
  default = 256
}

variable "memory" {
  type    = number
  default = 512
}

variable "desired_count" {
  type    = number
  default = 1
}


variable "certificate_arn" {
  type = string
}

variable "domain_name" {
  type = string
}
