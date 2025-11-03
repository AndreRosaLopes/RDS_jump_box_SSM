terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Configure the AWS Provider
provider "aws" {
  region = local.region

  default_tags {
    tags = {
      Project        = local.project
      Owner          = local.owner
      Environment    = var.environment
      Reference_date = local.reference_date
    }
  }
}