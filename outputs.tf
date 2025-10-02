output "resource_group_name" {
  description = "Name of the created resource group"
  value       = azurerm_resource_group.main.name
}

output "vnet_id" {
  description = "ID of the virtual network"
  value       = module.networking.vnet_id
}

output "app_subnet_id" {
  description = "ID of the application subnet"
  value       = module.networking.app_subnet_id
}

output "db_subnet_id" {
  description = "ID of the database subnet"
  value       = module.networking.db_subnet_id
}

output "vmss_id" {
  description = "ID of the Virtual Machine Scale Set"
  value       = module.compute.vmss_id
}

output "aks_id" {
  description = "ID of the AKS cluster"
  value       = module.compute.aks_id
}

output "storage_account_name" {
  description = "Name of the storage account"
  value       = module.storage.storage_account_name
}

output "sql_server_fqdn" {
  description = "Fully qualified domain name of the SQL server"
  value       = module.storage.sql_server_fqdn
}

output "key_vault_uri" {
  description = "URI of the Key Vault"
  value       = module.security.key_vault_uri
}

output "log_analytics_workspace_id" {
  description = "ID of the Log Analytics workspace"
  value       = module.monitoring.log_analytics_workspace_id
}

output "application_insights_key" {
  description = "Instrumentation key of the Application Insights instance"
  value       = module.monitoring.application_insights_key
  sensitive   = true
}