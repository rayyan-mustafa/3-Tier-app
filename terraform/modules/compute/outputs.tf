output "ec2_security_group_id" {
  description = "Security group ID of the EC2 app tier"
  value       = aws_security_group.ec2.id
}

output "ec2_instance_id" {
  description = "EC2 instance ID (used by CloudWatch alarms)"
  value       = aws_instance.app.id
}

output "alb_dns_name" {
  description = "Public URL of the Application Load Balancer"
  value       = aws_lb.app.dns_name
}

output "alb_arn_suffix" {
  description = "ALB ARN suffix (used by CloudWatch alarms)"
  value       = aws_lb.app.arn_suffix
}

output "ecr_repository_url" {
  description = "ECR repository URL for pushing Docker images"
  value       = aws_ecr_repository.app.repository_url
}

output "ecr_repository_arn" {
  description = "ECR repository ARN"
  value       = aws_ecr_repository.app.arn
}
