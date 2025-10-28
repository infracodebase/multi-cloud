# Global IP Address
resource "google_compute_global_address" "main" {
  name    = "${var.project_name}-global-ip"
  project = var.project_id
}

# SSL Certificate
resource "google_compute_managed_ssl_certificate" "main" {
  name    = "${var.project_name}-ssl-cert"
  project = var.project_id

  managed {
    domains = [var.domain_name, "rstudio.${var.domain_name}", "shiny.${var.domain_name}"]
  }
}

# URL Map
resource "google_compute_url_map" "main" {
  name            = "${var.project_name}-url-map"
  default_service = google_compute_backend_service.rstudio.id
  project         = var.project_id

  host_rule {
    hosts        = ["rstudio.${var.domain_name}"]
    path_matcher = "rstudio"
  }

  host_rule {
    hosts        = ["shiny.${var.domain_name}"]
    path_matcher = "shiny"
  }

  path_matcher {
    name            = "rstudio"
    default_service = google_compute_backend_service.rstudio.id
  }

  path_matcher {
    name            = "shiny"
    default_service = google_compute_backend_service.shiny.id
  }
}

# Backend Services for Cloud Run
resource "google_compute_backend_service" "rstudio" {
  name        = "${var.project_name}-rstudio-backend"
  protocol    = "HTTP"
  port_name   = "http"
  timeout_sec = 30
  project     = var.project_id

  backend {
    group = google_compute_region_network_endpoint_group.rstudio.id
  }

  log_config {
    enable = true
  }
}

resource "google_compute_backend_service" "shiny" {
  name        = "${var.project_name}-shiny-backend"
  protocol    = "HTTP"
  port_name   = "http"
  timeout_sec = 30
  project     = var.project_id

  backend {
    group = google_compute_region_network_endpoint_group.shiny.id
  }

  log_config {
    enable = true
  }
}

# Network Endpoint Groups for Cloud Run
resource "google_compute_region_network_endpoint_group" "rstudio" {
  name                  = "${var.project_name}-rstudio-neg"
  network_endpoint_type = "SERVERLESS"
  region                = var.region
  project               = var.project_id

  cloud_run {
    service = google_cloud_run_service.rstudio.name
  }
}

resource "google_compute_region_network_endpoint_group" "shiny" {
  name                  = "${var.project_name}-shiny-neg"
  network_endpoint_type = "SERVERLESS"
  region                = var.region
  project               = var.project_id

  cloud_run {
    service = google_cloud_run_service.shiny.name
  }
}

# HTTP(S) Target Proxy
resource "google_compute_target_https_proxy" "main" {
  name             = "${var.project_name}-https-proxy"
  url_map          = google_compute_url_map.main.id
  ssl_certificates = [google_compute_managed_ssl_certificate.main.id]
  project          = var.project_id
}

# HTTP Target Proxy (redirects to HTTPS)
resource "google_compute_target_http_proxy" "main" {
  name    = "${var.project_name}-http-proxy"
  url_map = google_compute_url_map.redirect_https.id
  project = var.project_id
}

# URL Map for HTTP to HTTPS redirect
resource "google_compute_url_map" "redirect_https" {
  name    = "${var.project_name}-redirect-https"
  project = var.project_id

  default_url_redirect {
    https_redirect         = true
    redirect_response_code = "MOVED_PERMANENTLY_DEFAULT"
    strip_query            = false
  }
}

# Global Forwarding Rules
resource "google_compute_global_forwarding_rule" "https" {
  name       = "${var.project_name}-https-forwarding-rule"
  target     = google_compute_target_https_proxy.main.id
  port_range = "443"
  ip_address = google_compute_global_address.main.address
  project    = var.project_id
}

resource "google_compute_global_forwarding_rule" "http" {
  name       = "${var.project_name}-http-forwarding-rule"
  target     = google_compute_target_http_proxy.main.id
  port_range = "80"
  ip_address = google_compute_global_address.main.address
  project    = var.project_id
}

# Cloud Armor Security Policy
resource "google_compute_security_policy" "main" {
  name    = "${var.project_name}-security-policy"
  project = var.project_id

  # Default rule
  rule {
    action   = "allow"
    priority = "2147483647"
    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
    description = "Default allow rule"
  }

  # Rate limiting rule
  rule {
    action   = "rate_based_ban"
    priority = "1000"
    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
    description = "Rate limit rule"
    rate_limit_options {
      conform_action = "allow"
      exceed_action  = "deny(429)"
      enforce_on_key = "IP"
      rate_limit_threshold {
        count        = 100
        interval_sec = 60
      }
      ban_duration_sec = 600
    }
  }

  # OWASP rules
  rule {
    action   = "deny(403)"
    priority = "1001"
    match {
      expr {
        expression = "evaluatePreconfiguredExpr('sqli-stable')"
      }
    }
    description = "SQL injection protection"
  }

  rule {
    action   = "deny(403)"
    priority = "1002"
    match {
      expr {
        expression = "evaluatePreconfiguredExpr('xss-stable')"
      }
    }
    description = "Cross-site scripting protection"
  }
}

# Apply security policy to backend services
resource "google_compute_backend_service" "rstudio_with_policy" {
  name            = "${var.project_name}-rstudio-backend-secure"
  protocol        = "HTTP"
  port_name       = "http"
  timeout_sec     = 30
  project         = var.project_id
  security_policy = google_compute_security_policy.main.id

  backend {
    group = google_compute_region_network_endpoint_group.rstudio.id
  }

  log_config {
    enable = true
  }
}

resource "google_compute_backend_service" "shiny_with_policy" {
  name            = "${var.project_name}-shiny-backend-secure"
  protocol        = "HTTP"
  port_name       = "http"
  timeout_sec     = 30
  project         = var.project_id
  security_policy = google_compute_security_policy.main.id

  backend {
    group = google_compute_region_network_endpoint_group.shiny.id
  }

  log_config {
    enable = true
  }
}