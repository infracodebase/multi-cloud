# Network Outputs
output "project_id" {
  description = "The project ID"
  value       = var.project_id
}

output "vpc_network_name" {
  description = "Name of the VPC network"
  value       = google_compute_network.main.name
}

output "vpc_network_self_link" {
  description = "Self link of the VPC network"
  value       = google_compute_network.main.self_link
}

output "public_subnet_names" {
  description = "Names of the public subnets"
  value       = google_compute_subnetwork.public[*].name
}

output "private_subnet_names" {
  description = "Names of the private subnets"
  value       = google_compute_subnetwork.private[*].name
}

# Load Balancer Outputs
output "global_ip_address" {
  description = "Global IP address for load balancer"
  value       = google_compute_global_address.main.address
}

output "ssl_certificate_domains" {
  description = "Domains covered by SSL certificate"
  value       = google_compute_managed_ssl_certificate.main.managed[0].domains
}

# Cloud Run Outputs
output "rstudio_service_url" {
  description = "URL of the RStudio Cloud Run service"
  value       = google_cloud_run_service.rstudio.status[0].url
}

output "shiny_service_url" {
  description = "URL of the Shiny Cloud Run service"
  value       = google_cloud_run_service.shiny.status[0].url
}

output "artifact_registry_repository" {
  description = "Artifact Registry repository URL"
  value       = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.main.repository_id}"
}

# GKE Outputs
output "gke_cluster_name" {
  description = "Name of the GKE cluster"
  value       = google_container_cluster.main.name
}

output "gke_cluster_endpoint" {
  description = "Endpoint of the GKE cluster"
  value       = google_container_cluster.main.endpoint
  sensitive   = true
}

output "gke_cluster_ca_certificate" {
  description = "CA certificate of the GKE cluster"
  value       = google_container_cluster.main.master_auth[0].cluster_ca_certificate
  sensitive   = true
}

# Storage Outputs
output "data_bucket_name" {
  description = "Name of the data storage bucket"
  value       = google_storage_bucket.data.name
}

output "data_bucket_url" {
  description = "URL of the data storage bucket"
  value       = google_storage_bucket.data.url
}

output "filestore_instance_name" {
  description = "Name of the Filestore instance"
  value       = google_filestore_instance.main.name
}

output "filestore_ip_address" {
  description = "IP address of the Filestore instance"
  value       = google_filestore_instance.main.networks[0].ip_addresses[0]
}

# Database Outputs
output "sql_instance_name" {
  description = "Name of the Cloud SQL instance"
  value       = google_sql_database_instance.main.name
}

output "sql_instance_ip" {
  description = "IP address of the Cloud SQL instance"
  value       = google_sql_database_instance.main.private_ip_address
  sensitive   = true
}

output "sql_database_name" {
  description = "Name of the database"
  value       = google_sql_database.main.name
}

# BigQuery Outputs
output "bigquery_dataset_id" {
  description = "ID of the BigQuery dataset"
  value       = google_bigquery_dataset.main.dataset_id
}

output "bigquery_table_id" {
  description = "ID of the BigQuery analytics table"
  value       = google_bigquery_table.analytics_data.table_id
}

# Data Processing Outputs
output "dataproc_cluster_name" {
  description = "Name of the Dataproc cluster"
  value       = google_dataproc_cluster.main.name
}

output "pubsub_topic_name" {
  description = "Name of the Pub/Sub topic"
  value       = google_pubsub_topic.analytics_events.name
}

# Security Outputs
output "kms_key_ring_name" {
  description = "Name of the KMS key ring"
  value       = google_kms_key_ring.main.name
}

output "kms_crypto_key_name" {
  description = "Name of the KMS crypto key"
  value       = google_kms_crypto_key.main.name
}

output "security_policy_name" {
  description = "Name of the Cloud Armor security policy"
  value       = google_compute_security_policy.main.name
}

# Service Account Outputs
output "cloud_run_service_account_email" {
  description = "Email of the Cloud Run service account"
  value       = google_service_account.cloud_run.email
}

output "gke_nodes_service_account_email" {
  description = "Email of the GKE nodes service account"
  value       = google_service_account.gke_nodes.email
}

# Monitoring Outputs
output "monitoring_dashboard_url" {
  description = "URL of the monitoring dashboard"
  value       = "https://console.cloud.google.com/monitoring/dashboards/custom/${google_monitoring_dashboard.main.id}?project=${var.project_id}"
}

output "notification_channel_name" {
  description = "Name of the monitoring notification channel"
  value       = google_monitoring_notification_channel.email.name
}