# Instance Template for Managed Instance Group (MIG)
# This template defines the configuration for all instances in the MIG
resource "google_compute_instance_template" "default" {
  name_prefix  = "${var.environment}-${var.instance_template_config.name_prefix}"
  project      = var.project_id
  machine_type = var.instance_template_config.machine_type

  # Network interface configuration
  # Attaches the instance to the specified VPC network
  network_interface {
    network    = var.vpc_id
    subnetwork = values(var.subnet_ids)[0]  # Uses the first subnet by default
  }

  # Dynamic block for creating multiple disks
  # Supports boot disk and additional data disks
  dynamic "disk" {
    for_each = var.instance_template_config.disk_configs
    content {
      source_image = disk.value.source_image
      auto_delete  = disk.value.auto_delete
      boot         = disk.value.boot
      disk_size_gb = disk.value.disk_size_gb
      disk_type    = disk.value.disk_type
    }
  }

  # Metadata configuration including startup script
  metadata = {
    startup-script = var.instance_template_config.startup_script
  }

  # Service account configuration for instance identity and permissions
  service_account {
    email  = var.instance_template_config.service_account.email
    scopes = var.instance_template_config.service_account.scopes
  }

  # Tags for network firewall rules
  tags = var.instance_template_config.network_tags

  lifecycle {
    create_before_destroy = true
  }
}

# Health Check Configuration for MIG
# Ensures instances are healthy and ready to serve traffic
resource "google_compute_health_check" "autohealing" {
  name                = "${var.environment}-autohealing-health-check"
  project             = var.project_id
  check_interval_sec  = var.mig_config.health_check.check_interval_sec
  timeout_sec         = var.mig_config.health_check.timeout_sec
  healthy_threshold   = var.mig_config.health_check.healthy_threshold
  unhealthy_threshold = var.mig_config.health_check.unhealthy_threshold

  tcp_health_check {
    port = var.mig_config.health_check.port
  }
}

# Managed Instance Group
# Handles automatic scaling, updating, and instance management
resource "google_compute_instance_group_manager" "default" {
  name               = "${var.environment}-${var.mig_config.base_name}"
  project            = var.project_id
  base_instance_name = var.mig_config.base_name
  zone               = "${var.region}-a"
  target_size        = var.mig_config.target_size

  version {
    instance_template = google_compute_instance_template.default.id
  }

  # Auto-healing configuration
  auto_healing_policies {
    health_check      = google_compute_health_check.autohealing.id
    initial_delay_sec = var.mig_config.cooldown_period
  }

  update_policy {
    type                  = "PROACTIVE"
    minimal_action        = "REPLACE"
    max_surge_fixed       = 3
    max_unavailable_fixed = 0
  }
}

# Autoscaler Configuration
# Automatically adjusts the number of instances based on load
resource "google_compute_autoscaler" "default" {
  name    = "${var.environment}-autoscaler"
  project = var.project_id
  zone    = "${var.region}-a"
  target  = google_compute_instance_group_manager.default.id

  autoscaling_policy {
    max_replicas    = var.mig_config.max_replicas
    min_replicas    = var.mig_config.min_replicas
    cooldown_period = var.mig_config.cooldown_period

    # Dynamic CPU utilization scaling
    cpu_utilization {
      target = 0.7  # Target CPU utilization of 70%
    }

    # Custom metric based scaling
    dynamic "metric" {
      for_each = var.mig_config.autoscaling_metrics
      content {
        name   = metric.value.metric_name
        target = metric.value.target
        type   = "GAUGE"
      }
    }
  }
}

# GKE Cluster Configuration (Optional)
# Creates a Google Kubernetes Engine cluster if gke_config is provided
resource "google_container_cluster" "primary" {
  count                    = var.gke_config != null ? 1 : 0
  name                     = "${var.environment}-${var.gke_config.name}"
  project                  = var.project_id
  location                 = var.region
  remove_default_node_pool = true
  initial_node_count       = 1
  
  # Network configuration
  network    = var.vpc_id
  subnetwork = values(var.subnet_ids)[0]

  # Private cluster configuration
  private_cluster_config {
    enable_private_nodes    = var.gke_config.enable_private_nodes
    enable_private_endpoint = var.gke_config.enable_private_endpoint
    master_ipv4_cidr_block = "172.16.0.0/28"  # Master nodes CIDR
  }

  # IP allocation policy for pods and services
  ip_allocation_policy {
    cluster_secondary_range_name  = var.gke_config.network_config.pod_range_name
    services_secondary_range_name = var.gke_config.network_config.service_range_name
  }

  # Master authorized networks
  master_authorized_networks_config {
    dynamic "cidr_blocks" {
      for_each = var.gke_config.network_config.master_authorized_networks
      content {
        cidr_block   = cidr_blocks.value.cidr_block
        display_name = cidr_blocks.value.display_name
      }
    }
  }

  # Maintenance window configuration
  maintenance_policy {
    recurring_window {
      start_time = var.gke_config.maintenance_window.time
      end_time   = var.gke_config.maintenance_window.duration
      recurrence = "FREQ=WEEKLY;BYDAY=${var.gke_config.maintenance_window.day}"
    }
  }
}

# GKE Node Pools
# Creates separate node pools for the GKE cluster with specific configurations
resource "google_container_node_pool" "pools" {
  for_each = var.gke_config != null ? { for pool in var.gke_config.node_pools : pool.name => pool } : {}
  
  name       = "${var.environment}-${each.value.name}"
  project    = var.project_id
  location   = var.region
  cluster    = google_container_cluster.primary[0].name
  
  # Autoscaling configuration
  autoscaling {
    min_node_count = each.value.min_count
    max_node_count = each.value.max_count
  }

  # Node configuration
  node_config {
    machine_type = each.value.machine_type
    disk_size_gb = each.value.disk_size_gb

    # OAuth scopes for node identity
    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]

    # Labels for node selection
    labels = each.value.labels

    # Taints for workload isolation
    dynamic "taint" {
      for_each = each.value.taints
      content {
        key    = taint.value.key
        value  = taint.value.value
        effect = taint.value.effect
      }
    }
  }
}