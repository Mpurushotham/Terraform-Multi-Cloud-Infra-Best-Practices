variable "environment" {
  description = "Environment name"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "storage_account_tier" {
  description = "Tier of the storage account"
  type        = string
  default     = "Standard"
}

variable "storage_account_replication" {
  description = "Replication type for the storage account"
  type        = string
  default     = "LRS"
}

variable "subnet_id" {
  description = "ID of the subnet for private endpoints"
  type        = string
}

variable "enable_sql" {
  description = "Whether to create Azure SQL Database"
  type        = bool
  default     = true
}

variable "sql_admin_login" {
  description = "Admin username for Azure SQL"
  type        = string
}

variable "sql_admin_password" {
  description = "Admin password for Azure SQL"
  type        = string
  sensitive   = true
}

variable "sql_database_name" {
  description = "Name of the SQL database"
  type        = string
}

variable "sql_sku_name" {
  description = "SKU name for Azure SQL"
  type        = string
  default     = "GP_Gen5_2"
}

variable "enable_cosmos_db" {
  description = "Whether to create Cosmos DB"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
}

variable "key_vault_id" {
  description = "ID of the Key Vault for storing secrets"
  type        = string
}