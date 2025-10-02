# Storage Account
resource "azurerm_storage_account" "main" {
  name                     = "st${var.environment}${random_string.storage_suffix.result}"
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = var.storage_account_tier
  account_replication_type = var.storage_account_replication
  tags                     = var.tags

  min_tls_version         = "TLS1_2"
  
  blob_properties {
    versioning_enabled = true
    
    container_delete_retention_policy {
      days = 7
    }
  }

  network_rules {
    default_action = "Deny"
    ip_rules       = []
    bypass         = ["AzureServices"]
  }
}

# Storage Container
resource "azurerm_storage_container" "main" {
  name                  = "${var.environment}-container"
  storage_account_name  = azurerm_storage_account.main.name
  container_access_type = "private"
}

# Private Endpoint for Storage Account
resource "azurerm_private_endpoint" "storage" {
  name                = "${var.environment}-storage-pe"
  resource_group_name = var.resource_group_name
  location            = var.location
  subnet_id           = var.subnet_id
  tags                = var.tags

  private_service_connection {
    name                           = "${var.environment}-storage-psc"
    private_connection_resource_id = azurerm_storage_account.main.id
    is_manual_connection          = false
    subresource_names            = ["blob"]
  }
}

# Azure SQL Server
resource "azurerm_mssql_server" "main" {
  count               = var.enable_sql ? 1 : 0
  name                = "${var.environment}-sql-server"
  resource_group_name = var.resource_group_name
  location            = var.location
  version            = "12.0"
  tags                = var.tags

  administrator_login          = var.sql_admin_login
  administrator_login_password = var.sql_admin_password

  public_network_access_enabled = false
  minimum_tls_version          = "1.2"

  identity {
    type = "SystemAssigned"
  }
}

# Azure SQL Database
resource "azurerm_mssql_database" "main" {
  count       = var.enable_sql ? 1 : 0
  name        = var.sql_database_name
  server_id   = azurerm_mssql_server.main[0].id
  sku_name    = var.sql_sku_name
  tags        = var.tags

  short_term_retention_policy {
    retention_days = 7
  }

  long_term_retention_policy {
    weekly_retention  = "P1W"
    monthly_retention = "P1M"
    yearly_retention  = "P1Y"
    week_of_year     = 1
  }
}

# Private Endpoint for SQL Server
resource "azurerm_private_endpoint" "sql" {
  count               = var.enable_sql ? 1 : 0
  name                = "${var.environment}-sql-pe"
  resource_group_name = var.resource_group_name
  location            = var.location
  subnet_id           = var.subnet_id
  tags                = var.tags

  private_service_connection {
    name                           = "${var.environment}-sql-psc"
    private_connection_resource_id = azurerm_mssql_server.main[0].id
    is_manual_connection          = false
    subresource_names            = ["sqlServer"]
  }
}

# Cosmos DB Account
resource "azurerm_cosmosdb_account" "main" {
  count               = var.enable_cosmos_db ? 1 : 0
  name                = "${var.environment}-cosmos"
  resource_group_name = var.resource_group_name
  location            = var.location
  offer_type         = "Standard"
  kind               = "GlobalDocumentDB"
  tags                = var.tags

  consistency_policy {
    consistency_level = "Session"
  }

  geo_location {
    location          = var.location
    failover_priority = 0
  }

  capabilities {
    name = "EnableServerless"
  }

  backup {
    type                = "Periodic"
    interval_in_minutes = 240
    retention_in_hours  = 8
  }
}

# Random string for unique names
resource "random_string" "storage_suffix" {
  length  = 8
  special = false
  upper   = false
}

# Store secrets in Key Vault
resource "azurerm_key_vault_secret" "storage_key" {
  name         = "${var.environment}-storage-key"
  value        = azurerm_storage_account.main.primary_access_key
  key_vault_id = var.key_vault_id
}

resource "azurerm_key_vault_secret" "sql_password" {
  count        = var.enable_sql ? 1 : 0
  name         = "${var.environment}-sql-password"
  value        = var.sql_admin_password
  key_vault_id = var.key_vault_id
}

# Diagnostic settings for Storage Account
resource "azurerm_monitor_diagnostic_setting" "storage" {
  name                       = "${var.environment}-storage-diagnostics"
  target_resource_id         = azurerm_storage_account.main.id
  storage_account_id         = azurerm_storage_account.main.id

  metric {
    category = "Transaction"
    enabled  = true

    retention_policy {
      enabled = true
      days    = 30
    }
  }
}

# Diagnostic settings for SQL Database
resource "azurerm_monitor_diagnostic_setting" "sql" {
  count                     = var.enable_sql ? 1 : 0
  name                       = "${var.environment}-sql-diagnostics"
  target_resource_id         = azurerm_mssql_database.main[0].id
  storage_account_id         = azurerm_storage_account.main.id

  metric {
    category = "Basic"
    enabled  = true

    retention_policy {
      enabled = true
      days    = 30
    }
  }
}