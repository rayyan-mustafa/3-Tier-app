terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket         = "3tier-app-tf-state-855750757811"
    key            = "dev/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "3tier-app-tf-locks"
    encrypt        = true
    kms_key_id     = "arn:aws:kms:us-east-1:855750757811:key/7aded94a-04ca-4042-92bc-7f14403ff58f"
  }
}

provider "aws" {
  region = "us-east-1"
}
