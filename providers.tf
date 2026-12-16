# providers.tf
# Tells Terraform which plugins (providers) it needs and how to talk to AWS.

terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # State lives in S3 so your laptop and GitHub Actions share it.
  # The bucket name is passed at init time (it contains your account ID):
  #   terraform init -backend-config="bucket=jenkins-tfstate-<ACCOUNT_ID>"
  backend "s3" {
    key          = "jenkins/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true # S3-native locking: stops two runs changing things at once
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
