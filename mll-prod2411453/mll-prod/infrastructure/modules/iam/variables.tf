variable "name_prefix" {
  description = "Prefix used for IAM resources (e.g. mll-qa)"
  type        = string
}

variable "tags" {
  description = "Tags applied to all IAM resources"
  type        = map(string)
  default     = {}
}
