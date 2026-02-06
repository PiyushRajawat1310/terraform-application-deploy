terraform {
  backend "s3" {
    bucket = "piyush-terraform-state-1770360385"
    key    = "strapi/dev/terraform.tfstate"
    region = "ap-south-1"
  }
}

