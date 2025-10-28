# Multi-Cloud Resource Mapping

This document provides a comprehensive mapping of equivalent resources across AWS, Azure, and GCP for the analytics platform architecture.

## Architecture Pattern Equivalence

| Component Category | AWS | Azure | GCP |
|-------------------|-----|-------|-----|
| **Compute Services** | ECS Fargate | Container Instances | Cloud Run |
| **Container Orchestration** | ECS Cluster | AKS (Alternative) | GKE |
| **Container Registry** | ECR | Container Registry | Artifact Registry |
| **Load Balancing** | Application Load Balancer | Application Gateway | Cloud Load Balancer |
| **Web Application Firewall** | WAF v2 | Web Application Firewall | Cloud Armor |
| **Object Storage** | S3 | Blob Storage | Cloud Storage |
| **File Storage** | EFS | Azure Files | Filestore |
| **Data Warehouse** | Athena + Glue | Synapse Analytics | BigQuery |
| **Database** | RDS/Aurora | SQL Database | Cloud SQL |
| **Networking** | VPC | Virtual Network | VPC |
| **DNS** | Route 53 | DNS Zones | Cloud DNS |
| **Monitoring** | CloudWatch | Monitor + Log Analytics | Cloud Monitoring |
| **Security Center** | GuardDuty + Security Hub | Security Center | Security Command Center |
| **Key Management** | KMS | Key Vault | Cloud KMS |
| **Identity & Access** | IAM | Active Directory | IAM |
| **File Transfer** | Transfer Family | Storage Account SFTP | Transfer Service |
| **Event Streaming** | N/A (EventBridge alt) | Event Hubs | Pub/Sub |
| **Data Processing** | DataSync | Data Factory | Dataflow/Dataproc |

## Detailed Resource Mapping

### Network Infrastructure

#### AWS Resources
- **VPC**: `aws_vpc.main`
- **Internet Gateway**: `aws_internet_gateway.main`
- **Public Subnets**: `aws_subnet.public[*]`
- **Private Subnets**: `aws_subnet.private[*]`
- **NAT Gateways**: `aws_nat_gateway.main[*]`
- **Route Tables**: `aws_route_table.public`, `aws_route_table.private[*]`
- **Security Groups**: `aws_security_group.alb`, `aws_security_group.ecs`, `aws_security_group.efs`

#### Azure Resources
- **Virtual Network**: `azurerm_virtual_network.main`
- **Public Subnets**: `azurerm_subnet.public[*]`
- **Private Subnets**: `azurerm_subnet.private[*]`
- **Network Security Groups**: `azurerm_network_security_group.public`, `azurerm_network_security_group.private`
- **Public IPs**: `azurerm_public_ip.rstudio`, `azurerm_public_ip.shiny`

#### GCP Resources
- **VPC Network**: `google_compute_network.main`
- **Public Subnets**: `google_compute_subnetwork.public[*]`
- **Private Subnets**: `google_compute_subnetwork.private[*]`
- **Cloud NAT**: `google_compute_router_nat.main`
- **Firewall Rules**: `google_compute_firewall.allow_internal`, `google_compute_firewall.allow_http_https`

### Compute & Containers

#### AWS Resources
- **ECS Cluster**: `aws_ecs_cluster.main`
- **ECS Services**: `aws_ecs_service.rstudio`, `aws_ecs_service.shiny`
- **Task Definitions**: `aws_ecs_task_definition.rstudio`, `aws_ecs_task_definition.shiny`
- **Auto Scaling**: `aws_appautoscaling_target.*`, `aws_appautoscaling_policy.*`
- **Container Registry**: `aws_ecr_repository.rstudio`, `aws_ecr_repository.shiny`

#### Azure Resources
- **Container Groups**: `azurerm_container_group.rstudio[*]`, `azurerm_container_group.shiny[*]`
- **Container Registry**: `azurerm_container_registry.main`

#### GCP Resources
- **Cloud Run Services**: `google_cloud_run_service.rstudio`, `google_cloud_run_service.shiny`
- **GKE Cluster**: `google_container_cluster.main` (alternative)
- **Artifact Registry**: `google_artifact_registry_repository.main`

### Load Balancing & Traffic Management

#### AWS Resources
- **Application Load Balancers**: `aws_lb.rstudio`, `aws_lb.shiny`
- **Target Groups**: `aws_lb_target_group.rstudio`, `aws_lb_target_group.shiny`
- **WAF**: `aws_wafv2_web_acl.main`
- **WAF Associations**: `aws_wafv2_web_acl_association.*`

#### Azure Resources
- **Load Balancers**: `azurerm_lb.rstudio`, `azurerm_lb.shiny`
- **Application Gateway**: `azurerm_application_gateway.main`
- **WAF Policy**: `azurerm_web_application_firewall_policy.main`

#### GCP Resources
- **Global Load Balancer**: `google_compute_url_map.main`
- **Backend Services**: `google_compute_backend_service.*`
- **Cloud Armor**: `google_compute_security_policy.main`
- **SSL Certificate**: `google_compute_managed_ssl_certificate.main`

### Storage

#### AWS Resources
- **S3 Buckets**: `aws_s3_bucket.data`, `aws_s3_bucket.cloudtrail`, `aws_s3_bucket.athena_results`
- **EFS**: `aws_efs_file_system.main`, `aws_efs_mount_target.main[*]`

#### Azure Resources
- **Storage Account**: `azurerm_storage_account.main`
- **Blob Container**: `azurerm_storage_container.data`
- **File Share**: `azurerm_storage_share.main`
- **SFTP Storage**: `azurerm_storage_account.sftp`

#### GCP Resources
- **Cloud Storage Buckets**: `google_storage_bucket.data`, `google_storage_bucket.logs`
- **Filestore**: `google_filestore_instance.main`

### Data Services

#### AWS Resources
- **Athena Workgroup**: `aws_athena_workgroup.main`
- **Glue Database**: `aws_glue_catalog_database.main`
- **Glue Table**: `aws_glue_catalog_table.analytics_data`
- **DataSync**: `aws_datasync_location_s3.*`

#### Azure Resources
- **Synapse Workspace**: `azurerm_synapse_workspace.main`
- **SQL Pool**: `azurerm_synapse_sql_pool.main`
- **Spark Pool**: `azurerm_synapse_spark_pool.main`
- **Data Factory**: `azurerm_data_factory.main`

#### GCP Resources
- **BigQuery Dataset**: `google_bigquery_dataset.main`
- **BigQuery Table**: `google_bigquery_table.analytics_data`
- **Cloud SQL**: `google_sql_database_instance.main`
- **Dataproc**: `google_dataproc_cluster.main`
- **Pub/Sub**: `google_pubsub_topic.analytics_events`

### File Transfer

#### AWS Resources
- **Transfer Family Server**: `aws_transfer_server.sftp`
- **Transfer User**: `aws_transfer_user.main`
- **SSH Key**: `aws_transfer_ssh_key.main`

#### Azure Resources
- **SFTP Storage Account**: `azurerm_storage_account.sftp`
- **Local User**: `azurerm_storage_account_local_user.sftp`

#### GCP Resources
- **Transfer Service**: `google_storage_transfer_service_agent_pool.main`

### Security & Monitoring

#### AWS Resources
- **CloudWatch Dashboard**: `aws_cloudwatch_dashboard.main`
- **CloudTrail**: `aws_cloudtrail.main`
- **GuardDuty**: `aws_guardduty_detector.main`
- **KMS**: `aws_kms_key.main`, `aws_kms_alias.main`
- **IAM Roles**: Various service roles

#### Azure Resources
- **Security Center**: `azurerm_security_center_subscription_pricing.*`
- **Key Vault**: `azurerm_key_vault.main`
- **Monitor Alerts**: `azurerm_monitor_metric_alert.*`
- **Log Analytics**: `azurerm_log_analytics_workspace.main`
- **Application Insights**: `azurerm_application_insights.main`

#### GCP Resources
- **Security Command Center**: `google_scc_notification_config.main`
- **Cloud KMS**: `google_kms_key_ring.main`, `google_kms_crypto_key.main`
- **Monitoring Dashboard**: `google_monitoring_dashboard.main`
- **Alert Policies**: `google_monitoring_alert_policy.*`
- **Binary Authorization**: `google_binary_authorization_policy.main`

## Service Architecture Differences

### Container Deployment Model

1. **AWS**: Uses ECS Fargate for serverless containers with auto-scaling
2. **Azure**: Uses Container Instances with manual scaling configuration
3. **GCP**: Uses Cloud Run for fully managed serverless containers

### Data Analytics Stack

1. **AWS**: Athena (serverless SQL) + Glue (data catalog) + S3 (data lake)
2. **Azure**: Synapse Analytics (integrated analytics) + Data Lake Storage Gen2
3. **GCP**: BigQuery (serverless data warehouse) + Cloud Storage

### Security Model

1. **AWS**: GuardDuty (threat detection) + Security Hub + WAF + Shield
2. **Azure**: Security Center + Key Vault + Application Gateway WAF
3. **GCP**: Security Command Center + Cloud Armor + Binary Authorization

### Networking Approach

1. **AWS**: Traditional VPC with explicit route tables and NAT gateways
2. **Azure**: Virtual Network with Network Security Groups and Application Gateway
3. **GCP**: VPC with implicit routing and Cloud NAT

## Well-Architected Framework Compliance

Each cloud implementation follows the respective well-architected framework principles:

### AWS Well-Architected Framework
- **Operational Excellence**: CloudWatch, CloudTrail
- **Security**: WAF, GuardDuty, KMS, private subnets
- **Reliability**: Multi-AZ, auto-scaling, health checks
- **Performance Efficiency**: Fargate, EFS, optimized instances
- **Cost Optimization**: Auto-scaling, spot instances capability
- **Sustainability**: Managed services, efficient resource usage

### Azure Well-Architected Framework
- **Cost Optimization**: Right-sized instances, auto-scaling
- **Operational Excellence**: Monitor, Log Analytics, Application Insights
- **Performance Efficiency**: Container Instances, Premium storage
- **Reliability**: Multi-region capability, backup configurations
- **Security**: Security Center, Key Vault, NSGs

### Google Cloud Architecture Framework
- **Cost Optimization**: Sustained use discounts, preemptible instances
- **Operational Excellence**: Cloud Monitoring, Cloud Logging
- **Performance**: Cloud Run auto-scaling, SSD persistent disks
- **Reliability**: Multi-zone deployment, health checks
- **Security**: IAM, VPC security, Binary Authorization