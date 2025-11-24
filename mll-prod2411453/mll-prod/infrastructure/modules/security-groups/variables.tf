variable "name_prefix" {
  description = "Name prefix (eg mll-qa)"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR (used if needed)"
  type        = string
  default     = ""
}

variable "frontend_port" {
  description = "Port where frontend listens (admin-app)"
  type        = number
  default     = 3000
}

variable "backend_ports" {
  description = "List of backend ports (used for rules)"
  type        = list(number)
  default     = [5000,5001,5002,5003,5004]
}

variable "allowed_ssh_cidrs" {
  description = "List of CIDRs allowed to SSH into instances (optional)"
  type        = list(string)
  default     = []
}

variable "frontend_calls_internal_https" {
  description = "Whether frontend calls internal ALB on HTTPS (443) in addition to HTTP"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}
