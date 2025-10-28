# General Variables
variable "aws_region" {
  description = "AWS region for deployment"
  type        = string
  default     = "us-west-2"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "prod"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "analytics-platform"
}

variable "common_tags" {
  description = "Common tags to be applied to all resources"
  type        = map(string)
  default = {
    Project     = "analytics-platform"
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}

# Networking Variables
variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
  default     = ["us-west-2a", "us-west-2b"]
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets"
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.20.0/24"]
}

# ECS Variables
variable "rstudio_cpu" {
  description = "CPU units for RStudio container (1024 = 1 vCPU)"
  type        = number
  default     = 2048
}

variable "rstudio_memory" {
  description = "Memory for RStudio container (in MB)"
  type        = number
  default     = 4096
}

variable "shiny_cpu" {
  description = "CPU units for Shiny container (1024 = 1 vCPU)"
  type        = number
  default     = 1024
}

variable "shiny_memory" {
  description = "Memory for Shiny container (in MB)"
  type        = number
  default     = 2048
}

variable "desired_capacity" {
  description = "Desired number of container instances"
  type        = number
  default     = 2
}

variable "max_capacity" {
  description = "Maximum number of container instances"
  type        = number
  default     = 10
}

variable "min_capacity" {
  description = "Minimum number of container instances"
  type        = number
  default     = 1
}

# Transfer Family Variables
variable "sftp_username" {
  description = "SFTP username"
  type        = string
  default     = "analytics-user"
}

# Domain Variables
variable "domain_name" {
  description = "Domain name for the application"
  type        = string
  default     = "analytics.example.com"
}

variable "certificate_arn" {
  description = "ARN of the SSL certificate"
  type        = string
  default     = ""
}