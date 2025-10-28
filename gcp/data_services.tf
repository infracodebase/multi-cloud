# BigQuery Dataset
resource "google_bigquery_dataset" "main" {
  dataset_id                  = replace("${var.project_name}_dataset", "-", "_")
  friendly_name               = "${var.project_name} Analytics Dataset"
  description                 = "Dataset for analytics platform"
  location                    = var.region
  project                     = var.project_id
  default_table_expiration_ms = 3600000

  default_encryption_configuration {
    kms_key_name = google_kms_crypto_key.main.id
  }

  labels = var.common_labels
}

# BigQuery Table for analytics data
resource "google_bigquery_table" "analytics_data" {
  dataset_id = google_bigquery_dataset.main.dataset_id
  table_id   = "analytics_data"
  project    = var.project_id

  time_partitioning {
    type  = "DAY"
    field = "timestamp"
  }

  clustering = ["user_id", "event_type"]

  schema = jsonencode([
    {
      name = "timestamp"
      type = "TIMESTAMP"
      mode = "REQUIRED"
    },
    {
      name = "user_id"
      type = "STRING"
      mode = "REQUIRED"
    },
    {
      name = "event_type"
      type = "STRING"
      mode = "REQUIRED"
    },
    {
      name = "value"
      type = "FLOAT64"
      mode = "NULLABLE"
    },
    {
      name = "metadata"
      type = "JSON"
      mode = "NULLABLE"
    }
  ])

  labels = var.common_labels
}

# Cloud SQL for metadata and application data
resource "google_sql_database_instance" "main" {
  name             = "${var.project_name}-db-${random_id.suffix.hex}"
  database_version = "POSTGRES_15"
  region           = var.region
  project          = var.project_id

  settings {
    tier      = "db-f1-micro"
    disk_size = 20
    disk_type = "PD_SSD"

    backup_configuration {
      enabled    = true
      start_time = "03:00"
    }

    ip_configuration {
      ipv4_enabled    = false
      private_network = google_compute_network.main.id
      require_ssl     = true
    }

    database_flags {
      name  = "log_checkpoints"
      value = "on"
    }

    database_flags {
      name  = "log_connections"
      value = "on"
    }

    database_flags {
      name  = "log_disconnections"
      value = "on"
    }

    maintenance_window {
      day          = 7
      hour         = 3
      update_track = "stable"
    }

    user_labels = var.common_labels
  }

  deletion_protection = false
}

resource "google_sql_database" "main" {
  name     = "${replace(var.project_name, "-", "_")}_db"
  instance = google_sql_database_instance.main.name
  project  = var.project_id
}

resource "google_sql_user" "main" {
  name     = "analytics_user"
  instance = google_sql_database_instance.main.name
  password = "secure-password-123!"
  project  = var.project_id
}

# Private Service Connection for Cloud SQL
resource "google_compute_global_address" "private_ip_address" {
  name          = "${var.project_name}-private-ip"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = google_compute_network.main.id
  project       = var.project_id
}

resource "google_service_networking_connection" "private_vpc_connection" {
  network                 = google_compute_network.main.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_ip_address.name]
}

# Dataflow template for data processing
resource "google_storage_bucket_object" "dataflow_template" {
  name   = "templates/analytics-pipeline"
  bucket = google_storage_bucket.data.name
  source = "/dev/null" # Placeholder - would contain actual template

  metadata = var.common_labels
}

# Dataproc cluster for big data processing
resource "google_dataproc_cluster" "main" {
  name    = "${var.project_name}-dataproc"
  region  = var.region
  project = var.project_id

  cluster_config {
    master_config {
      num_instances = 1
      machine_type  = "e2-standard-2"
      disk_config {
        boot_disk_type    = "pd-ssd"
        boot_disk_size_gb = 30
      }
    }

    worker_config {
      num_instances = 2
      machine_type  = "e2-standard-2"
      disk_config {
        boot_disk_type    = "pd-ssd"
        boot_disk_size_gb = 30
      }
    }

    software_config {
      image_version = "2.0-debian10"
      optional_components = ["JUPYTER", "ZEPPELIN"]
    }

    gce_cluster_config {
      zone     = var.zone
      network  = google_compute_network.main.name
      subnetwork = google_compute_subnetwork.private[0].name
      tags     = ["analytics-services"]

      shielded_instance_config {
        enable_secure_boot          = true
        enable_vtpm                 = true
        enable_integrity_monitoring = true
      }
    }

    encryption_config {
      kms_key_name = google_kms_crypto_key.main.id
    }

    lifecycle_config {
      idle_delete_ttl = "3600s" # 1 hour
    }
  }

  labels = var.common_labels
}

# Storage Transfer Service job (replaced agent pool)
resource "google_storage_transfer_job" "main" {
  description = "${var.project_name} data transfer job"
  project     = var.project_id

  transfer_spec {
    gcs_data_source {
      bucket_name = google_storage_bucket.data.name
      path        = "raw-data/"
    }
    gcs_data_sink {
      bucket_name = google_storage_bucket.data.name
      path        = "processed-data/"
    }
  }

  status = "DISABLED" # Enable when needed
}

# Pub/Sub topic for event streaming
resource "google_pubsub_topic" "analytics_events" {
  name    = "${var.project_name}-analytics-events"
  project = var.project_id

  labels = var.common_labels

  message_retention_duration = "604800s" # 7 days

  schema_settings {
    schema   = google_pubsub_schema.analytics_events.id
    encoding = "JSON"
  }
}

resource "google_pubsub_schema" "analytics_events" {
  name       = "${var.project_name}-analytics-schema"
  type       = "AVRO"
  project    = var.project_id
  definition = jsonencode({
    type = "record"
    name = "AnalyticsEvent"
    fields = [
      { name = "timestamp", type = "long" },
      { name = "user_id", type = "string" },
      { name = "event_type", type = "string" },
      { name = "value", type = ["null", "double"], default = null }
    ]
  })
}

resource "google_pubsub_subscription" "analytics_events" {
  name    = "${var.project_name}-analytics-subscription"
  topic   = google_pubsub_topic.analytics_events.name
  project = var.project_id

  message_retention_duration = "1200s"
  retain_acked_messages      = false
  ack_deadline_seconds       = 20

  expiration_policy {
    ttl = "300000.5s"
  }

  retry_policy {
    minimum_backoff = "10s"
    maximum_backoff = "600s"
  }

  dead_letter_policy {
    dead_letter_topic     = google_pubsub_topic.dead_letter.id
    max_delivery_attempts = 10
  }

  labels = var.common_labels
}

resource "google_pubsub_topic" "dead_letter" {
  name    = "${var.project_name}-dead-letter"
  project = var.project_id

  labels = var.common_labels
}