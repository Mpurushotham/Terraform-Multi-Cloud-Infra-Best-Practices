variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "environment" {
  description = "Environment (dev, staging, prod)"
  type        = string
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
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

variable "sql_admin_login" {
  description = "Admin username for Azure SQL"
  type        = string
  default     = "sqladmin"
}

variable "sql_admin_password" {
  description = "Admin password for Azure SQL"
  type        = string
  sensitive   = true
}