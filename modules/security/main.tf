# Data source for current client configuration
data "azuread_client_config" "current" {}

# Key Vault
resource "azurerm_key_vault" "main" {
  name                = "${var.environment}-kv-${random_string.kv_random.result}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tenant_id          = data.azuread_client_config.current.tenant_id
  sku_name           = var.key_vault_sku
  tags               = var.tags

  enabled_for_deployment          = var.enabled_for_deployment
  enabled_for_disk_encryption     = var.enabled_for_disk_encryption
  enabled_for_template_deployment = var.enabled_for_template_deployment

  purge_protection_enabled   = true
  soft_delete_retention_days = 7

  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
    ip_rules       = ["0.0.0.0/0"]
  }
}

# Key Vault Access Policy for the current user/service principal
resource "azurerm_key_vault_access_policy" "current_user" {
  key_vault_id = azurerm_key_vault.main.id
  tenant_id    = data.azuread_client_config.current.tenant_id
  object_id    = data.azuread_client_config.current.object_id

  key_permissions = [
    "Get", "List", "Update", "Create", "Delete",
    "Recover", "Backup", "Restore"
  ]

  secret_permissions = [
    "Get", "List", "Set", "Delete", "Recover",
    "Backup", "Restore"
  ]

  certificate_permissions = [
    "Get", "List", "Update", "Create", "Delete",
    "Recover", "Backup", "Restore"
  ]
}

# Managed Identity for VMs
resource "azurerm_user_assigned_identity" "vm_identity" {
  name                = "${var.environment}-vm-identity"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

# Key Vault Access Policy for VM Managed Identity
resource "azurerm_key_vault_access_policy" "vm" {
  key_vault_id = azurerm_key_vault.main.id
  tenant_id    = data.azuread_client_config.current.tenant_id
  object_id    = azurerm_user_assigned_identity.vm_identity.principal_id

  secret_permissions = [
    "Get", "List"
  ]
}

# Random string for Key Vault name
resource "random_string" "kv_random" {
  length  = 8
  special = false
  upper   = false
}

# Custom role for least privilege access
resource "azurerm_role_definition" "custom_role" {
  name        = "${var.environment}-custom-role"
  scope       = "/subscriptions/${data.azurerm_client_config.current.subscription_id}"
  description = "Custom role for least privilege access"

  permissions {
    actions = [
      "Microsoft.Storage/storageAccounts/blobServices/containers/read",
      "Microsoft.Storage/storageAccounts/blobServices/read"
    ]
    not_actions = []
  }

  assignable_scopes = [
    "/subscriptions/${data.azurerm_client_config.current.subscription_id}"
  ]
}

# Get current Azure RM client config
data "azurerm_client_config" "current" {}