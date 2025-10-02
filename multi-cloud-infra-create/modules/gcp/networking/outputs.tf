output "vpc_id" {
  description = "The ID of the VPC"
  value       = google_compute_network.vpc.id
}

output "vpc_name" {
  description = "The name of the VPC"
  value       = google_compute_network.vpc.name
}

output "vpc_self_link" {
  description = "The self-link of the VPC"
  value       = google_compute_network.vpc.self_link
}

output "subnet_ids" {
  description = "Map of subnet names to their IDs"
  value       = { for name, subnet in google_compute_subnetwork.subnets : name => subnet.id }
}

output "subnet_self_links" {
  description = "Map of subnet names to their self-links"
  value       = { for name, subnet in google_compute_subnetwork.subnets : name => subnet.self_link }
}

output "subnet_secondary_ranges" {
  description = "Map of subnet names to their secondary ranges"
  value = {
    for name, subnet in google_compute_subnetwork.subnets : name => {
      for range in subnet.secondary_ip_range : range.range_name => range.ip_cidr_range
    }
  }
}

output "nat_ips" {
  description = "List of NAT IP addresses (if NAT is enabled)"
  value       = var.nat_configs != null ? google_compute_router_nat.nat[0].nat_ips : []
}