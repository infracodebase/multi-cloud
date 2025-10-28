# Random suffix for unique naming
resource "random_id" "suffix" {
  byte_length = 4
}

# Data sources
data "google_client_config" "current" {}

# Enable required APIs
resource "google_project_service" "required_apis" {
  for_each = toset([
    "compute.googleapis.com",
    "container.googleapis.com",
    "run.googleapis.com",
    "cloudbuild.googleapis.com",
    "storage.googleapis.com",
    "bigquery.googleapis.com",
    "logging.googleapis.com",
    "monitoring.googleapis.com",
    "securitycenter.googleapis.com",
    "cloudkms.googleapis.com",
    "cloudsql.googleapis.com",
    "dataflow.googleapis.com",
    "dataproc.googleapis.com"
  ])

  service = each.key
  project = var.project_id

  disable_on_destroy = false
}

# VPC Network
resource "google_compute_network" "main" {
  name                    = "${var.project_name}-vpc"
  auto_create_subnetworks = false
  project                 = var.project_id

  depends_on = [google_project_service.required_apis]
}

# Public Subnets
resource "google_compute_subnetwork" "public" {
  count         = length(var.public_subnet_cidrs)
  name          = "${var.project_name}-public-subnet-${count.index + 1}"
  ip_cidr_range = var.public_subnet_cidrs[count.index]
  region        = var.region
  network       = google_compute_network.main.id
  project       = var.project_id

  secondary_ip_range {
    range_name    = "pods"
    ip_cidr_range = "192.168.${count.index * 16}.0/20"
  }

  secondary_ip_range {
    range_name    = "services"
    ip_cidr_range = "192.168.${(count.index * 16) + 16}.0/24"
  }
}

# Private Subnets
resource "google_compute_subnetwork" "private" {
  count         = length(var.private_subnet_cidrs)
  name          = "${var.project_name}-private-subnet-${count.index + 1}"
  ip_cidr_range = var.private_subnet_cidrs[count.index]
  region        = var.region
  network       = google_compute_network.main.id
  project       = var.project_id

  private_ip_google_access = true

  secondary_ip_range {
    range_name    = "pods"
    ip_cidr_range = "192.168.${(count.index * 16) + 32}.0/20"
  }

  secondary_ip_range {
    range_name    = "services"
    ip_cidr_range = "192.168.${(count.index * 16) + 48}.0/24"
  }
}

# NAT Router
resource "google_compute_router" "main" {
  name    = "${var.project_name}-router"
  region  = var.region
  network = google_compute_network.main.id
  project = var.project_id
}

resource "google_compute_router_nat" "main" {
  name                               = "${var.project_name}-nat"
  router                             = google_compute_router.main.name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
  project                            = var.project_id

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}

# Firewall Rules
resource "google_compute_firewall" "allow_internal" {
  name    = "${var.project_name}-allow-internal"
  network = google_compute_network.main.name
  project = var.project_id

  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "udp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "icmp"
  }

  source_ranges = ["10.0.0.0/16"]
}

resource "google_compute_firewall" "allow_http_https" {
  name    = "${var.project_name}-allow-http-https"
  network = google_compute_network.main.name
  project = var.project_id

  allow {
    protocol = "tcp"
    ports    = ["80", "443"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["http-server", "https-server"]
}

resource "google_compute_firewall" "allow_rstudio_shiny" {
  name    = "${var.project_name}-allow-rstudio-shiny"
  network = google_compute_network.main.name
  project = var.project_id

  allow {
    protocol = "tcp"
    ports    = ["8787", "3838"]
  }

  source_ranges = ["10.0.0.0/16"]
  target_tags   = ["analytics-services"]
}

# Cloud Storage Buckets
resource "google_storage_bucket" "data" {
  name          = "${var.project_name}-data-${random_id.suffix.hex}"
  location      = var.region
  storage_class = var.storage_class
  project       = var.project_id

  versioning {
    enabled = true
  }

  encryption {
    default_kms_key_name = google_kms_crypto_key.main.id
  }

  uniform_bucket_level_access = true

  labels = var.common_labels
}

resource "google_storage_bucket" "logs" {
  name          = "${var.project_name}-logs-${random_id.suffix.hex}"
  location      = var.region
  storage_class = var.storage_class
  project       = var.project_id

  lifecycle_rule {
    condition {
      age = 30
    }
    action {
      type = "Delete"
    }
  }

  uniform_bucket_level_access = true

  labels = var.common_labels
}

# Filestore instance for shared storage
resource "google_filestore_instance" "main" {
  name     = "${var.project_name}-filestore"
  location = var.zone
  tier     = "BASIC_HDD"
  project  = var.project_id

  file_shares {
    capacity_gb = 1024
    name        = "shared"

    nfs_export_options {
      ip_ranges   = ["10.0.0.0/16"]
      access_mode = "READ_WRITE"
      squash_mode = "NO_ROOT_SQUASH"
    }
  }

  networks {
    network = google_compute_network.main.name
    modes   = ["MODE_IPV4"]
  }

  labels = var.common_labels
}

# Cloud KMS for encryption
resource "google_kms_key_ring" "main" {
  name     = "${var.project_name}-keyring"
  location = var.region
  project  = var.project_id
}

resource "google_kms_crypto_key" "main" {
  name     = "${var.project_name}-key"
  key_ring = google_kms_key_ring.main.id

  rotation_period = "7776000s" # 90 days

  labels = var.common_labels
}