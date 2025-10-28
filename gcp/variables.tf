# General Variables
variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region for deployment"
  type        = string
  default     = "us-west2"
}

variable "zone" {
  description = "GCP zone for deployment"
  type        = string
  default     = "us-west2-a"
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

variable "common_labels" {
  description = "Common labels to be applied to all resources"
  type        = map(string)
  default = {
    project     = "analytics-platform"
    environment = "prod"
    managed-by  = "terraform"
  }
}

# Networking Variables
variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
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

# GKE Variables
variable "gke_num_nodes" {
  description = "Number of GKE nodes"
  type        = number
  default     = 2
}

variable "gke_machine_type" {
  description = "Machine type for GKE nodes"
  type        = string
  default     = "e2-standard-2"
}

variable "gke_disk_size_gb" {
  description = "Disk size in GB for GKE nodes"
  type        = number
  default     = 100
}

# Cloud Run Variables
variable "rstudio_cpu" {
  description = "CPU units for RStudio service"
  type        = string
  default     = "2"
}

variable "rstudio_memory" {
  description = "Memory for RStudio service"
  type        = string
  default     = "4Gi"
}

variable "shiny_cpu" {
  description = "CPU units for Shiny service"
  type        = string
  default     = "1"
}

variable "shiny_memory" {
  description = "Memory for Shiny service"
  type        = string
  default     = "2Gi"
}

variable "max_instances" {
  description = "Maximum number of instances"
  type        = number
  default     = 10
}

variable "min_instances" {
  description = "Minimum number of instances"
  type        = number
  default     = 1
}

# Storage Variables
variable "storage_class" {
  description = "Storage class for GCS buckets"
  type        = string
  default     = "STANDARD"
}

# Domain Variables
variable "domain_name" {
  description = "Domain name for the application"
  type        = string
  default     = "analytics.example.com"
}