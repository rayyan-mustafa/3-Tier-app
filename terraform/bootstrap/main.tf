terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

variable "aws_region" {
  description = "AWS region for remote state resources"
  type        = string
  default     = "us-east-1"
}

data "aws_caller_identity" "current" {}

# KMS key to encrypt Terraform state at rest
resource "aws_kms_key" "tf_state" {
  description             = "KMS key for encrypting Terraform remote state"
  deletion_window_in_days = 7
  enable_key_rotation     = true
}

resource "aws_kms_alias" "tf_state" {
  name          = "alias/3tier-tf-state"
  target_key_id = aws_kms_key.tf_state.key_id
}

# S3 bucket to store Terraform state (account ID makes the name globally unique)
resource "aws_s3_bucket" "tf_state" {
  bucket = "3tier-app-tf-state-${data.aws_caller_identity.current.account_id}"

  # Allows terraform destroy in bootstrap if you ever want to tear down everything
  force_destroy = true
}

resource "aws_s3_bucket_versioning" "tf_state" {
  bucket = aws_s3_bucket.tf_state.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "tf_state" {
  bucket = aws_s3_bucket.tf_state.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.tf_state.arn
      sse_algorithm     = "aws:kms"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "tf_state" {
  bucket = aws_s3_bucket.tf_state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# DynamoDB table for state locking (prevents two applies from corrupting state)
resource "aws_dynamodb_table" "tf_locks" {
  name         = "3tier-app-tf-locks"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }
}
