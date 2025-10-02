# Configure the Azure Provider
# This block sets up the Azure provider with necessary features
provider "azurerm" {
  features {
    # Enable Key Vault soft delete and purge protection
    key_vault {
      purge_soft_delete_on_destroy = false
      recover_soft_deleted_key_vaults = true
    }
  }
}

# Data source for current Azure context
# Used to get subscription and tenant details
data "azurerm_client_config" "current" {}

# Variables block for backend configuration
variable "environment" {
  description = "Environment name (dev, test, prod)"
  type        = string
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "eastus2"
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

# Local variables for consistent naming and tagging
locals {
  storage_account_name = lower(replace("tfstate${var.environment}${random_string.unique.result}", "/[^a-z0-9]/", ""))
  key_vault_name      = lower(replace("kv-tfstate-${var.environment}-${random_string.unique.result}", "/[^a-z0-9-]/", ""))
  
  common_tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Purpose     = "Terraform State Management"
    CreatedOn   = timestamp()
  }
}

# Random string for unique naming
resource "random_string" "unique" {
  length  = 6
  special = false
  upper   = false
}

# Resource Group for Terraform backend
resource "azurerm_resource_group" "terraform_state" {
  name     = var.resource_group_name
  location = var.location
  tags     = local.common_tags

  lifecycle {
    prevent_destroy = true
  }
}

# Storage Account for Terraform state
resource "azurerm_storage_account" "terraform_state" {
  name                      = local.storage_account_name
  resource_group_name       = azurerm_resource_group.terraform_state.name
  location                  = azurerm_resource_group.terraform_state.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  min_tls_version         = "TLS1_2"
  
  # Enable blob encryption
  blob_properties {
    versioning_enabled = true
    delete_retention_policy {
      days = 30
    }
    container_delete_retention_policy {
      days = 30
    }
  }

  # Network rules for security
  network_rules {
    default_action = "Deny"
    ip_rules       = ["YOUR_IP_ADDRESS"]  # Replace with your IP
    bypass         = ["AzureServices"]
  }

  tags = local.common_tags

  lifecycle {
    prevent_destroy = true
  }
}

# Container for Terraform state
resource "azurerm_storage_container" "terraform_state" {
  name                  = "tfstate"
  storage_account_name  = azurerm_storage_account.terraform_state.name
  container_access_type = "private"
}

# Key Vault for storing sensitive data
resource "azurerm_key_vault" "terraform_state" {
  name                        = local.key_vault_name
  location                    = azurerm_resource_group.terraform_state.location
  resource_group_name         = azurerm_resource_group.terraform_state.name
  enabled_for_disk_encryption = true
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  soft_delete_retention_days  = 7
  purge_protection_enabled    = true
  sku_name                   = "standard"

  # Enable RBAC for access control
  enable_rbac_authorization = true

  # Network rules for security
  network_acls {
    default_action = "Deny"
    ip_rules       = ["YOUR_IP_ADDRESS"]  # Replace with your IP
    bypass         = "AzureServices"
  }

  tags = local.common_tags

  lifecycle {
    prevent_destroy = true
  }
}

# Store storage access key in Key Vault
resource "azurerm_key_vault_secret" "storage_access_key" {
  name         = "terraform-backend-key"
  value        = azurerm_storage_account.terraform_state.primary_access_key
  key_vault_id = azurerm_key_vault.terraform_state.id

  lifecycle {
    prevent_destroy = true
  }
}

# Outputs for use in other configurations
output "storage_account_name" {
  value = azurerm_storage_account.terraform_state.name
}

output "container_name" {
  value = azurerm_storage_container.terraform_state.name
}

output "key_vault_name" {
  value = azurerm_key_vault.terraform_state.name
}

output "resource_group_name" {
  value = azurerm_resource_group.terraform_state.name
}