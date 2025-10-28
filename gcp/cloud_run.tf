# Artifact Registry for container images
resource "google_artifact_registry_repository" "main" {
  location      = var.region
  repository_id = "${var.project_name}-repo"
  description   = "Container repository for ${var.project_name}"
  format        = "DOCKER"
  project       = var.project_id

  labels = var.common_labels
}

# Service Account for Cloud Run
resource "google_service_account" "cloud_run" {
  account_id   = "${var.project_name}-cloud-run"
  display_name = "Cloud Run Service Account"
  project      = var.project_id
}

resource "google_project_iam_member" "cloud_run" {
  for_each = toset([
    "roles/storage.objectViewer",
    "roles/storage.objectCreator",
    "roles/bigquery.dataViewer",
    "roles/bigquery.jobUser",
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter"
  ])

  project = var.project_id
  role    = each.key
  member  = "serviceAccount:${google_service_account.cloud_run.email}"
}

# Cloud Run Service for RStudio
resource "google_cloud_run_service" "rstudio" {
  name     = "${var.project_name}-rstudio"
  location = var.region
  project  = var.project_id

  template {
    spec {
      service_account_name = google_service_account.cloud_run.email

      containers {
        image = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.main.repository_id}/rstudio:latest"

        ports {
          container_port = 8787
        }

        resources {
          limits = {
            cpu    = var.rstudio_cpu
            memory = var.rstudio_memory
          }
        }

        env {
          name  = "DISABLE_AUTH"
          value = "true"
        }

        env {
          name  = "GCS_BUCKET"
          value = google_storage_bucket.data.name
        }

        # Cloud Run doesn't support NFS volumes, use GCS instead
      }
    }

    metadata {
      annotations = {
        "autoscaling.knative.dev/maxScale"         = tostring(var.max_instances)
        "autoscaling.knative.dev/minScale"         = tostring(var.min_instances)
        "run.googleapis.com/vpc-access-connector"  = google_vpc_access_connector.main.name
        "run.googleapis.com/vpc-access-egress"     = "all-traffic"
      }

      labels = var.common_labels
    }
  }

  traffic {
    percent         = 100
    latest_revision = true
  }

  depends_on = [google_project_service.required_apis]
}

# Cloud Run Service for Shiny
resource "google_cloud_run_service" "shiny" {
  name     = "${var.project_name}-shiny"
  location = var.region
  project  = var.project_id

  template {
    spec {
      service_account_name = google_service_account.cloud_run.email

      containers {
        image = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.main.repository_id}/shiny:latest"

        ports {
          container_port = 3838
        }

        resources {
          limits = {
            cpu    = var.shiny_cpu
            memory = var.shiny_memory
          }
        }

        env {
          name  = "GCS_BUCKET"
          value = google_storage_bucket.data.name
        }

        # Cloud Run doesn't support NFS volumes, use GCS instead
      }
    }

    metadata {
      annotations = {
        "autoscaling.knative.dev/maxScale"         = tostring(var.max_instances)
        "autoscaling.knative.dev/minScale"         = tostring(var.min_instances)
        "run.googleapis.com/vpc-access-connector"  = google_vpc_access_connector.main.name
        "run.googleapis.com/vpc-access-egress"     = "all-traffic"
      }

      labels = var.common_labels
    }
  }

  traffic {
    percent         = 100
    latest_revision = true
  }

  depends_on = [google_project_service.required_apis]
}

# VPC Access Connector for Cloud Run
resource "google_vpc_access_connector" "main" {
  name          = "${var.project_name}-vpc-connector"
  region        = var.region
  ip_cidr_range = "10.8.0.0/28"
  network       = google_compute_network.main.name
  project       = var.project_id

  depends_on = [google_project_service.required_apis]
}

# Cloud Run IAM for public access (adjust as needed)
resource "google_cloud_run_service_iam_member" "rstudio_public" {
  service  = google_cloud_run_service.rstudio.name
  location = google_cloud_run_service.rstudio.location
  role     = "roles/run.invoker"
  member   = "allUsers"
  project  = var.project_id
}

resource "google_cloud_run_service_iam_member" "shiny_public" {
  service  = google_cloud_run_service.shiny.name
  location = google_cloud_run_service.shiny.location
  role     = "roles/run.invoker"
  member   = "allUsers"
  project  = var.project_id
}