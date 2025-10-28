# Container Groups for RStudio
resource "azurerm_container_group" "rstudio" {
  count               = var.min_replicas
  name                = "${var.project_name}-rstudio-${count.index}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  os_type             = "Linux"
  subnet_ids          = [azurerm_subnet.private[0].id]

  container {
    name   = "rstudio"
    image  = "${azurerm_container_registry.main.login_server}/rstudio:latest"
    cpu    = var.rstudio_cpu
    memory = var.rstudio_memory

    ports {
      port     = 8787
      protocol = "TCP"
    }

    environment_variables = {
      "DISABLE_AUTH" = "true"
    }

    volume {
      name       = "shared-storage"
      mount_path = "/home/rstudio"
      read_only  = false

      storage_account_name = azurerm_storage_account.main.name
      storage_account_key  = azurerm_storage_account.main.primary_access_key
      share_name           = azurerm_storage_share.main.name
    }

    liveness_probe {
      http_get {
        path   = "/"
        port   = 8787
        scheme = "Http"
      }
      initial_delay_seconds = 60
      period_seconds        = 30
      timeout_seconds       = 5
      failure_threshold     = 3
    }

    readiness_probe {
      http_get {
        path   = "/"
        port   = 8787
        scheme = "Http"
      }
      initial_delay_seconds = 30
      period_seconds        = 10
      timeout_seconds       = 5
      failure_threshold     = 3
    }
  }

  image_registry_credential {
    server   = azurerm_container_registry.main.login_server
    username = azurerm_container_registry.main.admin_username
    password = azurerm_container_registry.main.admin_password
  }

  diagnostics {
    log_analytics {
      workspace_id  = azurerm_log_analytics_workspace.main.workspace_id
      workspace_key = azurerm_log_analytics_workspace.main.primary_shared_key
    }
  }

  tags = var.common_tags
}

# Container Groups for Shiny
resource "azurerm_container_group" "shiny" {
  count               = var.min_replicas
  name                = "${var.project_name}-shiny-${count.index}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  os_type             = "Linux"
  subnet_ids          = [azurerm_subnet.private[1].id]

  container {
    name   = "shiny"
    image  = "${azurerm_container_registry.main.login_server}/shiny:latest"
    cpu    = var.shiny_cpu
    memory = var.shiny_memory

    ports {
      port     = 3838
      protocol = "TCP"
    }

    volume {
      name       = "shared-storage"
      mount_path = "/srv/shiny-server"
      read_only  = false

      storage_account_name = azurerm_storage_account.main.name
      storage_account_key  = azurerm_storage_account.main.primary_access_key
      share_name           = azurerm_storage_share.main.name
    }

    liveness_probe {
      http_get {
        path   = "/"
        port   = 3838
        scheme = "Http"
      }
      initial_delay_seconds = 60
      period_seconds        = 30
      timeout_seconds       = 5
      failure_threshold     = 3
    }

    readiness_probe {
      http_get {
        path   = "/"
        port   = 3838
        scheme = "Http"
      }
      initial_delay_seconds = 30
      period_seconds        = 10
      timeout_seconds       = 5
      failure_threshold     = 3
    }
  }

  image_registry_credential {
    server   = azurerm_container_registry.main.login_server
    username = azurerm_container_registry.main.admin_username
    password = azurerm_container_registry.main.admin_password
  }

  diagnostics {
    log_analytics {
      workspace_id  = azurerm_log_analytics_workspace.main.workspace_id
      workspace_key = azurerm_log_analytics_workspace.main.primary_shared_key
    }
  }

  tags = var.common_tags
}