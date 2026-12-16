# providers.tf
# Tells Terraform which plugins (providers) it needs and how to talk to AWS.

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# The AWS provider reads your credentials from ~/.aws (set up with `aws configure` or `aws login`).
provider "aws" {
  region = var.region

  # Every resource Terraform creates gets these tags, so you can find them in the console.
  default_tags {
    tags = {
      Project   = "jenkins-lab"
      ManagedBy = "terraform"
    }
  }
}
