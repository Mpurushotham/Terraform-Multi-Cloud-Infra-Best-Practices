# Storage Account
resource "azurerm_storage_account" "main" {
  name                     = "st${var.environment}${random_string.storage_random.result}"
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = var.storage_account_tier
  account_replication_type = var.storage_account_replication
  tags                     = var.tags

  blob_properties {
    versioning_enabled = true
    
    container_delete_retention_policy {
      days = 7
    }
  }

  network_rules {
    default_action = "Deny"
    ip_rules       = ["0.0.0.0/0"]
    bypass         = ["AzureServices"]
  }
}

# Storage Container
resource "azurerm_storage_container" "data" {
  name                  = "data"
  storage_account_name  = azurerm_storage_account.main.name
  container_access_type = "private"
}

# Azure SQL Server
resource "azurerm_mssql_server" "main" {
  name                         = "${var.environment}-sqlserver"
  resource_group_name          = var.resource_group_name
  location                     = var.location
  version                      = "12.0"
  administrator_login          = var.sql_admin_login
  administrator_login_password = var.sql_admin_password
  tags                        = var.tags

  azuread_administrator {
    login_username = "AzureAD Admin"
    object_id     = data.azuread_client_config.current.object_id
  }
}

# Azure SQL Database
resource "azurerm_mssql_database" "main" {
  name      = "${var.environment}-db"
  server_id = azurerm_mssql_server.main.id
  tags      = var.tags

  sku_name = "GP_S_Gen5_2"

  auto_pause_delay_in_minutes = 60
  min_capacity               = 0.5
  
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

# Random string for storage account name
resource "random_string" "storage_random" {
  length  = 8
  special = false
  upper   = false
}

# Get current Azure AD config
data "azuread_client_config" "current" {}