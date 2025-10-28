# Load Balancer for RStudio
resource "azurerm_lb" "rstudio" {
  name                = "${var.project_name}-rstudio-lb"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  sku                 = "Standard"

  frontend_ip_configuration {
    name                 = "rstudio-frontend"
    public_ip_address_id = azurerm_public_ip.rstudio.id
  }

  tags = var.common_tags
}

resource "azurerm_lb_backend_address_pool" "rstudio" {
  loadbalancer_id = azurerm_lb.rstudio.id
  name            = "rstudio-backend"
}

resource "azurerm_lb_probe" "rstudio" {
  loadbalancer_id = azurerm_lb.rstudio.id
  name            = "rstudio-probe"
  port            = 8787
  protocol        = "Http"
  request_path    = "/"
}

resource "azurerm_lb_rule" "rstudio" {
  loadbalancer_id                = azurerm_lb.rstudio.id
  name                           = "rstudio-rule"
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = 8787
  frontend_ip_configuration_name = "rstudio-frontend"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.rstudio.id]
  probe_id                       = azurerm_lb_probe.rstudio.id
}

# Load Balancer for Shiny
resource "azurerm_lb" "shiny" {
  name                = "${var.project_name}-shiny-lb"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  sku                 = "Standard"

  frontend_ip_configuration {
    name                 = "shiny-frontend"
    public_ip_address_id = azurerm_public_ip.shiny.id
  }

  tags = var.common_tags
}

resource "azurerm_lb_backend_address_pool" "shiny" {
  loadbalancer_id = azurerm_lb.shiny.id
  name            = "shiny-backend"
}

resource "azurerm_lb_probe" "shiny" {
  loadbalancer_id = azurerm_lb.shiny.id
  name            = "shiny-probe"
  port            = 3838
  protocol        = "Http"
  request_path    = "/"
}

resource "azurerm_lb_rule" "shiny" {
  loadbalancer_id                = azurerm_lb.shiny.id
  name                           = "shiny-rule"
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = 3838
  frontend_ip_configuration_name = "shiny-frontend"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.shiny.id]
  probe_id                       = azurerm_lb_probe.shiny.id
}

# Web Application Firewall Policy
resource "azurerm_web_application_firewall_policy" "main" {
  name                = "${var.project_name}-waf-policy"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  policy_settings {
    enabled                     = true
    mode                        = "Prevention"
    request_body_check          = true
    file_upload_limit_in_mb     = 100
    max_request_body_size_in_kb = 128
  }

  managed_rules {
    managed_rule_set {
      type    = "OWASP"
      version = "3.2"
    }
  }

  tags = var.common_tags
}

# Application Gateway with WAF
resource "azurerm_application_gateway" "main" {
  name                = "${var.project_name}-app-gateway"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  sku {
    name     = "WAF_v2"
    tier     = "WAF_v2"
    capacity = 2
  }

  gateway_ip_configuration {
    name      = "gateway-ip-config"
    subnet_id = azurerm_subnet.public[0].id
  }

  frontend_port {
    name = "frontend-port"
    port = 80
  }

  frontend_ip_configuration {
    name                 = "frontend-ip-config"
    public_ip_address_id = azurerm_public_ip.rstudio.id
  }

  backend_address_pool {
    name = "rstudio-backend"
  }

  backend_address_pool {
    name = "shiny-backend"
  }

  backend_http_settings {
    name                  = "rstudio-http-settings"
    cookie_based_affinity = "Disabled"
    port                  = 8787
    protocol              = "Http"
    request_timeout       = 60
  }

  backend_http_settings {
    name                  = "shiny-http-settings"
    cookie_based_affinity = "Disabled"
    port                  = 3838
    protocol              = "Http"
    request_timeout       = 60
  }

  http_listener {
    name                           = "rstudio-listener"
    frontend_ip_configuration_name = "frontend-ip-config"
    frontend_port_name             = "frontend-port"
    protocol                       = "Http"
  }

  request_routing_rule {
    name                       = "rstudio-routing-rule"
    rule_type                  = "Basic"
    http_listener_name         = "rstudio-listener"
    backend_address_pool_name  = "rstudio-backend"
    backend_http_settings_name = "rstudio-http-settings"
    priority                   = 1
  }

  firewall_policy_id = azurerm_web_application_firewall_policy.main.id

  tags = var.common_tags
}