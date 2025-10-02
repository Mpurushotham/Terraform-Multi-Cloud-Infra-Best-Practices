output "vnet_id" {
  description = "ID of the virtual network"
  value       = azurerm_virtual_network.main.id
}

output "vnet_name" {
  description = "Name of the virtual network"
  value       = azurerm_virtual_network.main.name
}

output "subnet_ids" {
  description = "Map of subnet names to IDs"
  value       = { for k, v in azurerm_subnet.subnets : k => v.id }
}

output "nsg_ids" {
  description = "Map of NSG names to IDs"
  value       = { for k, v in azurerm_network_security_group.main : k => v.id }
}

output "bastion_host_id" {
  description = "ID of the Bastion Host (if enabled)"
  value       = var.enable_bastion ? azurerm_bastion_host.main[0].id : null
}

output "route_table_id" {
  description = "ID of the route table"
  value       = azurerm_route_table.main.id
}

output "network_watcher_id" {
  description = "ID of the Network Watcher"
  value       = azurerm_network_watcher.main.id
}