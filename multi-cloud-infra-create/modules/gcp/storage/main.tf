# Cloud Storage Buckets
# Creates secure and scalable object storage with lifecycle management
resource "google_storage_bucket" "buckets" {
  for_each = { for bucket in var.storage_buckets : bucket.name => bucket }

  name          = "${var.environment}-${each.value.name}"
  project       = var.project_id
  location      = each.value.location
  storage_class = each.value.storage_class
  force_destroy = var.environment != "prod"  # Safer deletion in non-prod environments

  # Enable versioning for data protection and recovery
  versioning {
    enabled = each.value.versioning
  }

  # Uniform bucket-level access for simplified permissions
  uniform_bucket_level_access = true

  # Dynamic lifecycle rules for automated data management
  dynamic "lifecycle_rule" {
    for_each = each.value.lifecycle_rules
    content {
      action {
        type          = lifecycle_rule.value.action.type
        storage_class = lifecycle_rule.value.action.storage_class
      }
      condition {
        age                   = lifecycle_rule.value.condition.age
        created_before        = lifecycle_rule.value.condition.created_before
        with_state           = lifecycle_rule.value.condition.with_state
        matches_storage_class = lifecycle_rule.value.condition.matches_storage_class
        num_newer_versions    = lifecycle_rule.value.condition.num_newer_versions
      }
    }
  }
}

# Cloud Storage IAM Bindings
# Manages fine-grained access control for buckets
resource "google_storage_bucket_iam_member" "bucket_iam" {
  for_each = {
    for binding in flatten([
      for bucket in var.storage_buckets : [
        for iam in bucket.iam_members : {
          bucket = bucket.name
          role   = iam.role
          member = iam.member
        }
      ]
    ]) : "${binding.bucket}-${binding.role}-${binding.member}" => binding
  }

  bucket = google_storage_bucket.buckets["${each.value.bucket}"].name
  role   = each.value.role
  member = each.value.member
}

# Private Service Access for Cloud SQL
# Enables secure private connectivity to Cloud SQL instances
resource "google_compute_global_address" "private_ip_address" {
  name          = "${var.environment}-private-ip-address"
  project       = var.project_id
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = var.vpc_id
}

resource "google_service_networking_connection" "private_vpc_connection" {
  network                 = var.vpc_id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_ip_address.name]
}

# Cloud SQL Instance
# Managed relational database with high availability and backup features
resource "google_sql_database_instance" "instance" {
  name                = "${var.environment}-${var.cloud_sql_config.name}"
  project             = var.project_id
  region              = var.region
  database_version    = var.cloud_sql_config.database_version
  deletion_protection = var.environment == "prod"  # Protect production databases

  # Instance configuration including HA settings
  settings {
    tier              = var.cloud_sql_config.tier
    availability_type = var.cloud_sql_config.availability_type
    disk_size         = var.cloud_sql_config.disk_size

    # IP configuration for private access
    ip_configuration {
      ipv4_enabled    = false
      private_network = var.cloud_sql_config.private_network
      require_ssl     = true
    }

    # Backup configuration for data protection
    backup_configuration {
      enabled                        = var.cloud_sql_config.backup_configuration.enabled
      start_time                    = var.cloud_sql_config.backup_configuration.start_time
      location                      = var.cloud_sql_config.backup_configuration.location
      point_in_time_recovery_enabled = var.cloud_sql_config.backup_configuration.point_in_time_recovery
      transaction_log_retention_days = var.cloud_sql_config.backup_configuration.transaction_log_retention_days
      backup_retention_settings {
        retained_backups = var.cloud_sql_config.backup_configuration.retained_backups
      }
    }

    # Database flags for custom configuration
    dynamic "database_flags" {
      for_each = var.cloud_sql_config.database_flags
      content {
        name  = database_flags.value.name
        value = database_flags.value.value
      }
    }

    # Maintenance window for planned updates
    maintenance_window {
      day          = var.cloud_sql_config.maintenance_window.day
      hour         = var.cloud_sql_config.maintenance_window.hour
      update_track = var.cloud_sql_config.maintenance_window.update_track
    }
  }

  depends_on = [google_service_networking_connection.private_vpc_connection]
}