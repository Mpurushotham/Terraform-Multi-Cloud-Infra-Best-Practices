# Instance Template Outputs
output "instance_template_id" {
  description = "The ID of the instance template"
  value       = google_compute_instance_template.default.id
}

output "instance_template_self_link" {
  description = "The self-link of the instance template"
  value       = google_compute_instance_template.default.self_link
}

# Managed Instance Group Outputs
output "instance_group_manager_id" {
  description = "The ID of the instance group manager"
  value       = google_compute_instance_group_manager.default.id
}

output "instance_group_manager_self_link" {
  description = "The self-link of the instance group manager"
  value       = google_compute_instance_group_manager.default.self_link
}

output "instance_group_manager_instance_group" {
  description = "The instance group URL of the managed instance group"
  value       = google_compute_instance_group_manager.default.instance_group
}

# Autoscaler Outputs
output "autoscaler_id" {
  description = "The ID of the autoscaler"
  value       = google_compute_autoscaler.default.id
}

output "autoscaler_self_link" {
  description = "The self-link of the autoscaler"
  value       = google_compute_autoscaler.default.self_link
}

# GKE Cluster Outputs (Conditional)
output "gke_cluster_id" {
  description = "The ID of the GKE cluster (if created)"
  value       = var.gke_config != null ? google_container_cluster.primary[0].id : null
}

output "gke_cluster_endpoint" {
  description = "The endpoint of the GKE cluster (if created)"
  value       = var.gke_config != null ? google_container_cluster.primary[0].endpoint : null
}

output "gke_cluster_master_version" {
  description = "The master version of the GKE cluster (if created)"
  value       = var.gke_config != null ? google_container_cluster.primary[0].master_version : null
}

output "gke_node_pools" {
  description = "Map of node pool names to their details (if GKE cluster is created)"
  value       = var.gke_config != null ? {
    for name, pool in google_container_node_pool.pools : name => {
      id          = pool.id
      node_count  = pool.initial_node_count
      version     = pool.version
      autoscaling = pool.autoscaling[0]
    }
  } : null
}