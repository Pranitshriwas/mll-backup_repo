variable "name_prefix" {
  type        = string
}

variable "public_subnets" {
  type        = list(string)
}

variable "vpc_id" {
  type        = string
}

variable "alb_sg_id" {
  type        = string
}

variable "certificate_arn" {
  type        = string
}

variable "domain_name" {
  type        = string
}

variable "tags" {
  type        = map(string)
  default     = {}
}

variable "services" {
  description = "Services for ALB routing"
  type = map(object({
    port         = number
    health_check = string
    path         = string
    priority     = number
  }))
}
