resource "google_compute_network" "vpc" {
  name                            = var.vpc_name
  project                         = var.project_id
  auto_create_subnetworks        = false
  delete_default_routes_on_create = false
  routing_mode                   = "GLOBAL"
}

resource "google_compute_subnetwork" "subnets" {
  for_each      = var.subnet_configs
  name          = each.key
  project       = var.project_id
  region        = each.value.region
  network       = google_compute_network.vpc.id
  ip_cidr_range = each.value.cidr_range

  dynamic "secondary_ip_range" {
    for_each = flatten([
      for range_name, ranges in each.value.secondary_ranges : [
        for range in ranges : {
          range_name    = range.range_name
          ip_cidr_range = range.ip_cidr_range
        }
      ]
    ])
    content {
      range_name    = secondary_ip_range.value.range_name
      ip_cidr_range = secondary_ip_range.value.ip_cidr_range
    }
  }
}

resource "google_compute_firewall" "rules" {
  for_each    = { for idx, rule in var.firewall_rules : rule.name => rule }
  name        = "${var.environment}-${each.value.name}"
  project     = var.project_id
  network     = google_compute_network.vpc.id
  description = each.value.description
  direction   = each.value.direction
  priority    = each.value.priority

  source_ranges = each.value.direction == "INGRESS" ? each.value.ranges : null
  target_tags   = each.value.tags
  
  dynamic "allow" {
    for_each = each.value.protocols
    content {
      protocol = allow.value
      ports    = each.value.ports
    }
  }
}

# Cloud Router for NAT Gateway
resource "google_compute_router" "router" {
  count   = var.nat_configs != null ? 1 : 0
  name    = "${var.environment}-router"
  project = var.project_id
  region  = var.region
  network = google_compute_network.vpc.id
}

# NAT Gateway
resource "google_compute_router_nat" "nat" {
  count                              = var.nat_configs != null ? 1 : 0
  name                              = var.nat_configs.name
  project                           = var.project_id
  router                            = google_compute_router.router[0].name
  region                            = var.region
  nat_ip_allocate_option           = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = var.nat_configs.source_subnetwork_ip_ranges_to_nat
  min_ports_per_vm                 = var.nat_configs.min_ports_per_vm

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}