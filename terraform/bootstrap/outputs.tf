output "state_bucket_name" {
  description = "S3 bucket name for Terraform remote state"
  value       = aws_s3_bucket.tf_state.bucket
}

output "dynamodb_table_name" {
  description = "DynamoDB table name for Terraform state locking"
  value       = aws_dynamodb_table.tf_locks.name
}

output "kms_key_arn" {
  description = "KMS key ARN used for state encryption"
  value       = aws_kms_key.tf_state.arn
}
