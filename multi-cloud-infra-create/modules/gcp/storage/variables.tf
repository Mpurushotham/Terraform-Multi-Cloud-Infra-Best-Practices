# Basic project configuration
variable "project_id" {
  description = "The GCP project ID where resources will be created"
  type        = string
}

variable "region" {
  description = "The GCP region for resource deployment"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, test, prod) for resource naming and tagging"
  type        = string
}

# Cloud Storage Configuration
variable "storage_buckets" {
  description = "Configuration for Cloud Storage buckets"
  type = list(object({
    name          = string
    location      = string
    storage_class = string
    versioning    = bool
    lifecycle_rules = list(object({
      action = object({
        type          = string
        storage_class = optional(string)
      })
      condition = object({
        age                   = optional(number)
        created_before        = optional(string)
        with_state           = optional(string)
        matches_storage_class = optional(list(string))
        num_newer_versions    = optional(number)
      })
    }))
    # IAM configuration
    iam_members = list(object({
      role   = string
      member = string
    }))
  }))
  default = []
}

# Cloud SQL Configuration
variable "cloud_sql_config" {
  description = "Configuration for Cloud SQL instances"
  type = object({
    name                = string
    database_version    = string
    tier                = string
    availability_type   = string
    disk_size          = number
    backup_enabled     = bool
    binary_log_enabled = bool
    # High availability and backup settings
    backup_configuration = object({
      enabled                   = bool
      start_time               = string
      location                 = optional(string)
      point_in_time_recovery   = optional(bool)
      transaction_log_retention_days = optional(number)
      retained_backups         = optional(number)
    })
    # Database flags
    database_flags = list(object({
      name  = string
      value = string
    }))
    # Maintenance window
    maintenance_window = object({
      day          = number
      hour         = number
      update_track = string
    })
    # Private connectivity
    private_network = string
  })
}

# Network Configuration
variable "vpc_id" {
  description = "The ID of the VPC where storage resources will be connected"
  type        = string
}

variable "subnet_ids" {
  description = "Map of subnet names to their IDs for private service access"
  type        = map(string)
}