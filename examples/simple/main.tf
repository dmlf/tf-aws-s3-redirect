
terraform {
  required_version = ">= 1.3.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

variable "region" {
  type    = string
  default = "eu-west-3"
}

module "s3_redirect" {
  source = "../../modules/s3-redirect"

  domain = "rdir.ovh"
  redirects = {
    "dmlf"              = "https://github.com/dmlf"
  }

  create_dns_record = false
  hosted_zone_name  = "rdir.ovh"

  tags = {
    project = "test-redirects"
    owner   = "infra"
  }
}
