output "storage_account_id" {
  description = "ID of the storage account"
  value       = azurerm_storage_account.main.id
}

output "storage_account_name" {
  description = "Name of the storage account"
  value       = azurerm_storage_account.main.name
}

output "primary_blob_endpoint" {
  description = "Primary blob endpoint URL"
  value       = azurerm_storage_account.main.primary_blob_endpoint
}

output "storage_container_id" {
  description = "ID of the storage container"
  value       = azurerm_storage_container.main.id
}

output "sql_server_id" {
  description = "ID of the SQL server (if enabled)"
  value       = var.enable_sql ? azurerm_mssql_server.main[0].id : null
}

output "sql_server_fqdn" {
  description = "Fully qualified domain name of the SQL server (if enabled)"
  value       = var.enable_sql ? azurerm_mssql_server.main[0].fully_qualified_domain_name : null
}

output "sql_database_id" {
  description = "ID of the SQL database (if enabled)"
  value       = var.enable_sql ? azurerm_mssql_database.main[0].id : null
}

output "cosmos_db_endpoint" {
  description = "Endpoint of the Cosmos DB account (if enabled)"
  value       = var.enable_cosmos_db ? azurerm_cosmosdb_account.main[0].endpoint : null
}

output "cosmos_db_connection_strings" {
  description = "Connection strings for the Cosmos DB account (if enabled)"
  value       = var.enable_cosmos_db ? azurerm_cosmosdb_account.main[0].connection_strings : null
  sensitive   = true
}

output "storage_private_endpoint_ip" {
  description = "Private IP address of the storage private endpoint"
  value       = azurerm_private_endpoint.storage.private_service_connection[0].private_ip_address
}

output "sql_private_endpoint_ip" {
  description = "Private IP address of the SQL private endpoint (if enabled)"
  value       = var.enable_sql ? azurerm_private_endpoint.sql[0].private_service_connection[0].private_ip_address : null
}