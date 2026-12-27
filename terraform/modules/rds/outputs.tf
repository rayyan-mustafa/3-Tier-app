output "db_endpoint" {
  description = "RDS Postgres endpoint (host:port)"
  value       = aws_db_instance.main.endpoint
}

output "db_instance_id" {
  description = "RDS instance identifier (used by CloudWatch alarms)"
  value       = aws_db_instance.main.identifier
}

output "db_password_ssm_path" {
  description = "SSM Parameter Store path for the DB password"
  value       = aws_ssm_parameter.db_password.name
}
