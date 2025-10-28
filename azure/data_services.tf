# Synapse Analytics Workspace
resource "azurerm_synapse_workspace" "main" {
  name                                 = "${var.project_name}-synapse-${random_id.suffix.hex}"
  resource_group_name                  = azurerm_resource_group.main.name
  location                             = azurerm_resource_group.main.location
  storage_data_lake_gen2_filesystem_id = azurerm_storage_data_lake_gen2_filesystem.main.id
  sql_administrator_login              = "sqladminuser"
  sql_administrator_login_password     = "H@Sh1CoR3!"

  managed_virtual_network_enabled = true

  identity {
    type = "SystemAssigned"
  }

  tags = var.common_tags
}

# Data Lake Storage Gen2 for Synapse
resource "azurerm_storage_data_lake_gen2_filesystem" "main" {
  name               = "synapse"
  storage_account_id = azurerm_storage_account.main.id
}

# Synapse SQL Pool (Data Warehouse)
resource "azurerm_synapse_sql_pool" "main" {
  name                 = "${replace(var.project_name, "-", "")}pool"
  synapse_workspace_id = azurerm_synapse_workspace.main.id
  sku_name             = "DW100c"
  create_mode          = "Default"

  tags = var.common_tags
}

# Synapse Spark Pool
resource "azurerm_synapse_spark_pool" "main" {
  name                 = "${replace(var.project_name, "-", "")}spark"
  synapse_workspace_id = azurerm_synapse_workspace.main.id
  node_size_family     = "MemoryOptimized"
  node_size            = "Small"
  cache_size           = 100

  auto_scale {
    max_node_count = 10
    min_node_count = 3
  }

  auto_pause {
    delay_in_minutes = 15
  }

  tags = var.common_tags
}

# Data Factory for ETL processes
resource "azurerm_data_factory" "main" {
  name                = "${var.project_name}-adf-${random_id.suffix.hex}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  identity {
    type = "SystemAssigned"
  }

  tags = var.common_tags
}

# SFTP Server using Storage Account
resource "azurerm_storage_account" "sftp" {
  name                     = "${replace(var.project_name, "-", "")}sftp${random_id.suffix.hex}"
  resource_group_name      = azurerm_resource_group.main.name
  location                 = azurerm_resource_group.main.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  is_hns_enabled           = true
  sftp_enabled             = true

  tags = var.common_tags
}

resource "azurerm_storage_container" "sftp" {
  name                  = "sftp-data"
  storage_account_name  = azurerm_storage_account.sftp.name
  container_access_type = "private"
}

# Generate SSH key for SFTP access
resource "tls_private_key" "sftp_key" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

# Local user for SFTP access
resource "azurerm_storage_account_local_user" "sftp" {
  name                 = "sftpuser"
  storage_account_id   = azurerm_storage_account.sftp.id
  ssh_key_enabled      = true
  ssh_password_enabled = false
  home_directory       = "sftp-data"

  permission_scope {
    permissions {
      read   = true
      write  = true
      delete = true
      list   = true
      create = true
    }
    service       = "blob"
    resource_name = azurerm_storage_container.sftp.name
  }

  ssh_authorized_key {
    key         = tls_private_key.sftp_key.public_key_openssh
    description = "SFTP Access Key"
  }
}