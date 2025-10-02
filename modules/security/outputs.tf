output "key_vault_id" {
  description = "ID of the Key Vault"
  value       = azurerm_key_vault.main.id
}

output "key_vault_uri" {
  description = "URI of the Key Vault"
  value       = azurerm_key_vault.main.vault_uri
}

output "vm_identity_id" {
  description = "ID of the VM managed identity"
  value       = azurerm_user_assigned_identity.vm_identity.id
}

output "vm_identity_principal_id" {
  description = "Principal ID of the VM managed identity"
  value       = azurerm_user_assigned_identity.vm_identity.principal_id
}

output "custom_role_id" {
  description = "ID of the custom role"
  value       = azurerm_role_definition.custom_role.role_definition_id
}