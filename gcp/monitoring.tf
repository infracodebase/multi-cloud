# Security Command Center notifications
resource "google_scc_notification_config" "main" {
  config_id    = "${var.project_name}-scc-notification"
  organization = "organizations/${data.google_client_config.current.project}"
  description  = "Security Command Center notifications"
  pubsub_topic = google_pubsub_topic.security_notifications.id

  streaming_config {
    filter = "category=\"MALWARE\" OR category=\"VULNERABILITY\""
  }
}

resource "google_pubsub_topic" "security_notifications" {
  name    = "${var.project_name}-security-notifications"
  project = var.project_id

  labels = var.common_labels
}

# Cloud Logging sinks
resource "google_logging_project_sink" "security_logs" {
  name        = "${var.project_name}-security-sink"
  project     = var.project_id
  destination = "bigquery.googleapis.com/projects/${var.project_id}/datasets/${google_bigquery_dataset.logs.dataset_id}"

  filter = <<-EOT
    protoPayload.serviceName="cloudaudit.googleapis.com"
    AND (
      protoPayload.methodName:"delete"
      OR protoPayload.methodName:"create"
      OR protoPayload.methodName:"update"
      OR protoPayload.methodName:"patch"
    )
  EOT

  unique_writer_identity = true
}

resource "google_bigquery_dataset" "logs" {
  dataset_id  = replace("${var.project_name}_logs", "-", "_")
  description = "Dataset for audit and security logs"
  location    = var.region
  project     = var.project_id

  labels = var.common_labels
}

# Grant BigQuery Data Editor role to the logging sink
resource "google_project_iam_member" "logging_sink_bigquery" {
  project = var.project_id
  role    = "roles/bigquery.dataEditor"
  member  = google_logging_project_sink.security_logs.writer_identity
}

# Monitoring alerting policies
resource "google_monitoring_alert_policy" "high_cpu" {
  display_name = "${var.project_name} High CPU Usage"
  project      = var.project_id
  combiner     = "OR"

  conditions {
    display_name = "Cloud Run CPU utilization"

    condition_threshold {
      filter          = "resource.type=\"cloud_run_revision\""
      comparison      = "COMPARISON_GT"
      threshold_value = 0.8
      duration        = "300s"

      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_RATE"
      }
    }
  }

  notification_channels = [google_monitoring_notification_channel.email.name]

  alert_strategy {
    auto_close = "86400s" # 24 hours
  }

  documentation {
    content = "High CPU usage detected in Cloud Run services"
  }
}

resource "google_monitoring_alert_policy" "error_rate" {
  display_name = "${var.project_name} High Error Rate"
  project      = var.project_id
  combiner     = "OR"

  conditions {
    display_name = "Cloud Run error rate"

    condition_threshold {
      filter          = "resource.type=\"cloud_run_revision\""
      comparison      = "COMPARISON_GT"
      threshold_value = 0.1
      duration        = "300s"

      aggregations {
        alignment_period     = "60s"
        per_series_aligner   = "ALIGN_RATE"
        cross_series_reducer = "REDUCE_MEAN"
        group_by_fields      = ["resource.labels.service_name"]
      }
    }
  }

  notification_channels = [google_monitoring_notification_channel.email.name]

  documentation {
    content = "High error rate detected in Cloud Run services"
  }
}

resource "google_monitoring_notification_channel" "email" {
  display_name = "${var.project_name} Email Notifications"
  project      = var.project_id
  type         = "email"

  labels = {
    email_address = "admin@example.com"
  }
}

# Custom dashboard
resource "google_monitoring_dashboard" "main" {
  dashboard_json = jsonencode({
    displayName = "${var.project_name} Dashboard"
    mosaicLayout = {
      tiles = [
        {
          width  = 6
          height = 4
          widget = {
            title = "Cloud Run CPU Utilization"
            xyChart = {
              dataSets = [
                {
                  timeSeriesQuery = {
                    timeSeriesFilter = {
                      filter = "resource.type=\"cloud_run_revision\""
                      aggregation = {
                        alignmentPeriod  = "60s"
                        perSeriesAligner = "ALIGN_RATE"
                      }
                    }
                  }
                  plotType = "LINE"
                }
              ]
            }
          }
        },
        {
          width  = 6
          height = 4
          xPos   = 6
          widget = {
            title = "Cloud Run Request Count"
            xyChart = {
              dataSets = [
                {
                  timeSeriesQuery = {
                    timeSeriesFilter = {
                      filter = "resource.type=\"cloud_run_revision\""
                      aggregation = {
                        alignmentPeriod  = "60s"
                        perSeriesAligner = "ALIGN_RATE"
                      }
                    }
                  }
                  plotType = "LINE"
                }
              ]
            }
          }
        },
        {
          width  = 12
          height = 4
          yPos   = 4
          widget = {
            title = "GCS Bucket Operations"
            xyChart = {
              dataSets = [
                {
                  timeSeriesQuery = {
                    timeSeriesFilter = {
                      filter = "resource.type=\"gcs_bucket\""
                      aggregation = {
                        alignmentPeriod  = "60s"
                        perSeriesAligner = "ALIGN_RATE"
                      }
                    }
                  }
                  plotType = "STACKED_BAR"
                }
              ]
            }
          }
        }
      ]
    }
  })
  project = var.project_id
}

# Binary Authorization policy
resource "google_binary_authorization_policy" "main" {
  project = var.project_id

  admission_whitelist_patterns {
    name_pattern = "${var.region}-docker.pkg.dev/${var.project_id}/*"
  }

  default_admission_rule {
    evaluation_mode  = "REQUIRE_ATTESTATION"
    enforcement_mode = "ENFORCED_BLOCK_AND_AUDIT_LOG"

    require_attestations_by = [
      google_binary_authorization_attestor.build.name
    ]
  }

  global_policy_evaluation_mode = "ENABLE"
}

resource "google_binary_authorization_attestor" "build" {
  name    = "${var.project_name}-build-attestor"
  project = var.project_id

  attestation_authority_note {
    note_reference = google_container_analysis_note.build.name

    public_keys {
      id = "build-key"
      pkix_public_key {
        public_key_pem      = tls_private_key.build_attestation.public_key_pem
        signature_algorithm = "RSA_PSS_2048_SHA256"
      }
    }
  }
}

resource "google_container_analysis_note" "build" {
  name    = "${var.project_name}-build-note"
  project = var.project_id

  attestation_authority {
    hint {
      human_readable_name = "Build attestation note"
    }
  }
}

resource "tls_private_key" "build_attestation" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

# Workload Identity for secure service communication
resource "google_service_account" "workload_identity" {
  account_id   = "${var.project_name}-workload-identity"
  display_name = "Workload Identity Service Account"
  project      = var.project_id
}

resource "google_service_account_iam_binding" "workload_identity" {
  service_account_id = google_service_account.workload_identity.name
  role               = "roles/iam.workloadIdentityUser"

  members = [
    "serviceAccount:${var.project_id}.svc.id.goog[default/kubernetes-service-account]"
  ]
}