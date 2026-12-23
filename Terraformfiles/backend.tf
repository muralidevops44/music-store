# Backend values are supplied during `terraform init` via backend.hcl.
# This keeps the state bucket name out of this source file.
terraform {
  backend "s3" {
    bucket = "muralitej3"
    key    = "dev/terraform.tfstate"
    region = "us-east-1"
  }
}