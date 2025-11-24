terraform {
  backend "s3" {
    bucket         = "mll-terraform-state-mumbai-production"      # your real bucket
    key            = "qa/terraform.tfstate"     # exact key from S3
    region         = "ap-south-1"
    dynamodb_table = "mll-terraform-state-mumbai-production-locks"       # lock table used earlier
    encrypt        = true
  }
}