# Network Outputs
output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = aws_subnet.private[*].id
}

# Load Balancer Outputs
output "rstudio_alb_dns_name" {
  description = "DNS name of the RStudio load balancer"
  value       = aws_lb.rstudio.dns_name
}

output "rstudio_alb_zone_id" {
  description = "Zone ID of the RStudio load balancer"
  value       = aws_lb.rstudio.zone_id
}

output "shiny_alb_dns_name" {
  description = "DNS name of the Shiny load balancer"
  value       = aws_lb.shiny.dns_name
}

output "shiny_alb_zone_id" {
  description = "Zone ID of the Shiny load balancer"
  value       = aws_lb.shiny.zone_id
}

# ECS Outputs
output "ecs_cluster_id" {
  description = "ID of the ECS cluster"
  value       = aws_ecs_cluster.main.id
}

output "ecs_cluster_arn" {
  description = "ARN of the ECS cluster"
  value       = aws_ecs_cluster.main.arn
}

# ECR Outputs
output "rstudio_repository_url" {
  description = "URL of the RStudio ECR repository"
  value       = aws_ecr_repository.rstudio.repository_url
}

output "shiny_repository_url" {
  description = "URL of the Shiny ECR repository"
  value       = aws_ecr_repository.shiny.repository_url
}

# Storage Outputs
output "s3_data_bucket_name" {
  description = "Name of the S3 data bucket"
  value       = aws_s3_bucket.data.bucket
}

output "s3_data_bucket_arn" {
  description = "ARN of the S3 data bucket"
  value       = aws_s3_bucket.data.arn
}

output "efs_file_system_id" {
  description = "ID of the EFS file system"
  value       = aws_efs_file_system.main.id
}

output "efs_file_system_dns_name" {
  description = "DNS name of the EFS file system"
  value       = aws_efs_file_system.main.dns_name
}

# Transfer Family Outputs
output "sftp_server_endpoint" {
  description = "Endpoint of the SFTP server"
  value       = aws_transfer_server.sftp.endpoint
}

output "sftp_server_id" {
  description = "ID of the SFTP server"
  value       = aws_transfer_server.sftp.id
}

output "sftp_private_key" {
  description = "Private key for SFTP access"
  value       = tls_private_key.sftp_key.private_key_pem
  sensitive   = true
}

# Athena Outputs
output "athena_workgroup_name" {
  description = "Name of the Athena workgroup"
  value       = aws_athena_workgroup.main.name
}

output "glue_database_name" {
  description = "Name of the Glue database"
  value       = aws_glue_catalog_database.main.name
}

# Monitoring Outputs
output "cloudwatch_dashboard_url" {
  description = "URL of the CloudWatch dashboard"
  value       = "https://${data.aws_region.current.name}.console.aws.amazon.com/cloudwatch/home?region=${data.aws_region.current.name}#dashboards:name=${aws_cloudwatch_dashboard.main.dashboard_name}"
}

output "guardduty_detector_id" {
  description = "ID of the GuardDuty detector"
  value       = aws_guardduty_detector.main.id
}

# Security Outputs
output "waf_web_acl_arn" {
  description = "ARN of the WAF Web ACL"
  value       = aws_wafv2_web_acl.main.arn
}

output "kms_key_id" {
  description = "ID of the KMS key"
  value       = aws_kms_key.main.key_id
}

output "kms_key_arn" {
  description = "ARN of the KMS key"
  value       = aws_kms_key.main.arn
}