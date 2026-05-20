// Provider configuration for the Remote State Bootstrap module
// Specifies required Terraform version and AWS provider details.
terraform {
    // Minimum Terraform version required for this module
    required_version = ">= 1.11.0"

  required_providers {
    aws = {
            // AWS provider source
            source  = "hashicorp/aws"
            // Use AWS provider version 6.x
            version = "~> 6.0"
    }
  }
}

// AWS provider instance used by the module
provider "aws" {
    // AWS region supplied by the caller
    region = var.aws_region
}
