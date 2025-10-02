# Basic project configuration variables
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

# GCE Instance Group Configuration
variable "instance_template_config" {
  description = "Configuration for the instance template used in MIG"
  type = object({
    name_prefix  = string
    machine_type = string
    # Disk configurations for the instances
    disk_configs = list(object({
      source_image = string
      disk_size_gb = number
      disk_type    = string
      auto_delete  = bool
      boot         = bool
    }))
    # Network tags for firewall rules
    network_tags  = list(string)
    # Startup script for instance initialization
    startup_script = string
    # Service account configuration
    service_account = object({
      email  = string
      scopes = list(string)
    })
  })
}

# Managed Instance Group (MIG) Configuration
variable "mig_config" {
  description = "Configuration for the Managed Instance Group"
  type = object({
    base_name          = string
    target_size        = number
    min_replicas      = number
    max_replicas      = number
    cooldown_period    = number
    # Health check configuration
    health_check = object({
      check_interval_sec  = number
      timeout_sec        = number
      healthy_threshold  = number
      unhealthy_threshold = number
      port               = number
    })
    # Autoscaling metrics
    autoscaling_metrics = list(object({
      metric_name = string
      target     = number
    }))
  })
}

# GKE Cluster Configuration
variable "gke_config" {
  description = "Configuration for the GKE cluster"
  type = object({
    name                    = string
    node_pools = list(object({
      name         = string
      machine_type = string
      min_count    = number
      max_count    = number
      disk_size_gb = number
      # Node labels and taints for workload scheduling
      labels       = map(string)
      taints      = list(object({
        key    = string
        value  = string
        effect = string
      }))
    }))
    # Networking configuration for the cluster
    network_config = object({
      pod_range_name     = string
      service_range_name = string
      master_authorized_networks = list(object({
        cidr_block   = string
        display_name = string
      }))
    })
    # Security and maintenance configurations
    maintenance_window = object({
      day           = string
      time          = string
      duration      = string
    })
    enable_private_nodes    = bool
    enable_private_endpoint = bool
  })
  default = null
}

# Network Configuration References
variable "vpc_id" {
  description = "The ID of the VPC where compute resources will be created"
  type        = string
}

variable "subnet_ids" {
  description = "Map of subnet names to their IDs for compute resource placement"
  type        = map(string)
}