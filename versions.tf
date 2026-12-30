terraform {
  required_version = ">= 1.9"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Run with credentials for the organization's management account, or for a
# delegated administrator that is allowed to manage tag policies.
provider "aws" {
  region = var.region
}
