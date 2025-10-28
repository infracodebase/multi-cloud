# Network Outputs
output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.main.name
}

output "virtual_network_id" {
  description = "ID of the virtual network"
  value       = azurerm_virtual_network.main.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = azurerm_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = azurerm_subnet.private[*].id
}

# Load Balancer Outputs
output "rstudio_public_ip" {
  description = "Public IP address for RStudio"
  value       = azurerm_public_ip.rstudio.ip_address
}

output "shiny_public_ip" {
  description = "Public IP address for Shiny"
  value       = azurerm_public_ip.shiny.ip_address
}

output "application_gateway_public_ip" {
  description = "Public IP of the Application Gateway"
  value       = azurerm_public_ip.rstudio.ip_address
}

# Container Outputs
output "container_registry_login_server" {
  description = "Login server for the container registry"
  value       = azurerm_container_registry.main.login_server
}

output "container_registry_admin_username" {
  description = "Admin username for the container registry"
  value       = azurerm_container_registry.main.admin_username
  sensitive   = true
}

# Storage Outputs
output "storage_account_name" {
  description = "Name of the storage account"
  value       = azurerm_storage_account.main.name
}

output "storage_account_primary_blob_endpoint" {
  description = "Primary blob endpoint of the storage account"
  value       = azurerm_storage_account.main.primary_blob_endpoint
}

output "file_share_name" {
  description = "Name of the Azure file share"
  value       = azurerm_storage_share.main.name
}

# SFTP Outputs
output "sftp_endpoint" {
  description = "SFTP endpoint"
  value       = azurerm_storage_account.sftp.primary_blob_endpoint
}

output "sftp_username" {
  description = "SFTP username"
  value       = azurerm_storage_account_local_user.sftp.name
}

# Data Services Outputs
output "synapse_workspace_name" {
  description = "Name of the Synapse workspace"
  value       = azurerm_synapse_workspace.main.name
}

output "synapse_sql_pool_name" {
  description = "Name of the Synapse SQL pool"
  value       = azurerm_synapse_sql_pool.main.name
}

output "data_factory_name" {
  description = "Name of the Data Factory"
  value       = azurerm_data_factory.main.name
}

# Monitoring Outputs
output "log_analytics_workspace_id" {
  description = "ID of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.main.id
}

output "application_insights_instrumentation_key" {
  description = "Instrumentation key for Application Insights"
  value       = azurerm_application_insights.main.instrumentation_key
  sensitive   = true
}

output "key_vault_uri" {
  description = "URI of the Key Vault"
  value       = azurerm_key_vault.main.vault_uri
}

# Security Outputs
output "waf_policy_id" {
  description = "ID of the Web Application Firewall policy"
  value       = azurerm_web_application_firewall_policy.main.id
}