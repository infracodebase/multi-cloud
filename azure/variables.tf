# General Variables
variable "location" {
  description = "Azure region for deployment"
  type        = string
  default     = "West US 2"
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
variable "vnet_address_space" {
  description = "Address space for the virtual network"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "public_subnet_prefixes" {
  description = "Address prefixes for public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_prefixes" {
  description = "Address prefixes for private subnets"
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.20.0/24"]
}

# Container Variables
variable "rstudio_cpu" {
  description = "CPU units for RStudio container"
  type        = number
  default     = 2
}

variable "rstudio_memory" {
  description = "Memory for RStudio container (in GB)"
  type        = number
  default     = 4
}

variable "shiny_cpu" {
  description = "CPU units for Shiny container"
  type        = number
  default     = 1
}

variable "shiny_memory" {
  description = "Memory for Shiny container (in GB)"
  type        = number
  default     = 2
}

variable "min_replicas" {
  description = "Minimum number of container replicas"
  type        = number
  default     = 1
}

variable "max_replicas" {
  description = "Maximum number of container replicas"
  type        = number
  default     = 10
}

# Storage Variables
variable "storage_account_tier" {
  description = "Storage account tier"
  type        = string
  default     = "Standard"
}

variable "storage_replication_type" {
  description = "Storage replication type"
  type        = string
  default     = "LRS"
}

# Domain Variables
variable "domain_name" {
  description = "Domain name for the application"
  type        = string
  default     = "analytics.example.com"
}