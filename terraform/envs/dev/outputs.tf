output "alb_url" {
  description = "Public URL of your 3-tier app"
  value       = "http://${module.compute.alb_dns_name}"
}

output "ecr_repository_url" {
  description = "ECR repository URL"
  value       = module.compute.ecr_repository_url
}

output "rds_endpoint" {
  description = "RDS Postgres endpoint"
  value       = module.rds.db_endpoint
}

output "db_password_ssm_path" {
  description = "SSM Parameter Store path for DB password"
  value       = module.rds.db_password_ssm_path
}

output "github_actions_role_arn" {
  description = "IAM Role ARN to use in GitHub Actions OIDC"
  value       = module.github_oidc.github_actions_role_arn
}
