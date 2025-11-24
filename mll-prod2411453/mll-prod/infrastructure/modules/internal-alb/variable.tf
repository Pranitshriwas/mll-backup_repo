variable "name_prefix" { type = string }
variable "vpc_id" { type = string }
variable "private_subnets" { type = list(string) }
variable "internal_alb_sg_id" { type = string }

variable "backend_services" {
  type = map(object({
    port         = number
    health_check = string
    path         = string
    priority     = number
  }))
}

variable "tags" {
  type    = map(string)
  default = {}
}