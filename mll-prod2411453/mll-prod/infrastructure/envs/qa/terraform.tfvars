aws_region     = "ap-south-1"
env            = "prod"
project_name   = "mll"

vpc_cidr       = "10.2.0.0/16"
public_subnets = ["10.2.1.0/24", "10.2.2.0/24"]
private_subnets = ["10.2.3.0/24", "10.2.4.0/24"]

azs = ["ap-south-1a", "ap-south-1b"]

tags = {
  Project     = "mll"
  Environment = "prod"
  ManagedBy   = "Terraform"
}


key_name         = "mll-key-prod"
instance_type    = "t3.medium"

certificate_arn = "arn:aws:acm:ap-south-1:366865075708:certificate/677f74e6-3495-4b37-a43a-5224ecc35b4c"
domain_name     = "mahindralogistics.com"
