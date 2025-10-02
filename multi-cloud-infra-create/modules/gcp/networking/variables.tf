variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "region" {
  description = "The GCP region where resources will be created"
  type        = string
}

variable "environment" {
  description = "Environment (dev, test, prod)"
  type        = string
}

variable "vpc_name" {
  description = "Name of the VPC network"
  type        = string
}

variable "subnet_configs" {
  description = "Map of subnet configurations"
  type = map(object({
    cidr_range = string
    region     = string
    secondary_ranges = map(list(object({
      range_name    = string
      ip_cidr_range = string
    })))
  }))
}

variable "firewall_rules" {
  description = "List of firewall rules"
  type = list(object({
    name        = string
    description = string
    direction   = string
    priority    = number
    ranges      = list(string)
    ports       = list(string)
    protocols   = list(string)
    tags        = list(string)
  }))
  default = []
}

variable "nat_configs" {
  description = "Configuration for Cloud NAT"
  type = object({
    name                = string
    min_ports_per_vm    = number
    source_subnetwork_ip_ranges_to_nat = string
  })
  default = null
}