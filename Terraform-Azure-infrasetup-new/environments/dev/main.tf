# Provider Configuration
provider "azurerm" {
  features {
    # Enable recommended features
    key_vault {
      purge_soft_delete_on_destroy = false
      recover_soft_deleted_key_vaults = true
    }
    # Enable virtual machine features
    virtual_machine {
      delete_os_disk_on_deletion = true
    }
  }
}

# Backend Configuration for Terraform State
terraform {
  backend "azurerm" {
    # These values will be populated during terraform init
    # using backend-config parameters from pipeline
  }
}

# Local Variables for Consistent Naming and Tagging
locals {
  # Resource naming convention
  name_prefix = "${var.environment}-${var.project_name}"
  
  # Common tags for all resources
  common_tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
    CreatedOn   = timestamp()
  }

  # Network configuration
  vnet_address_space = var.environment == "prod" ? ["10.1.0.0/16"] : ["10.0.0.0/16"]
  subnet_configs = {
    web = {
      name = "web-subnet"
      address_prefixes = [var.environment == "prod" ? "10.1.1.0/24" : "10.0.1.0/24"]
    }
    app = {
      name = "app-subnet"
      address_prefixes = [var.environment == "prod" ? "10.1.2.0/24" : "10.0.2.0/24"]
    }
    db = {
      name = "db-subnet"
      address_prefixes = [var.environment == "prod" ? "10.1.3.0/24" : "10.0.3.0/24"]
    }
  }
}

# Resource Group Module
module "resource_group" {
  source = "../../modules/resource_group"
  
  name     = "${local.name_prefix}-rg"
  location = var.location
  tags     = local.common_tags
}

# Networking Module
module "networking" {
  source = "../../modules/networking"
  
  resource_group_name = module.resource_group.name
  location           = module.resource_group.location
  vnet_name          = "${local.name_prefix}-vnet"
  address_space      = local.vnet_address_space
  subnet_configs     = local.subnet_configs
  tags               = local.common_tags

  depends_on = [module.resource_group]
}

# Key Vault Module
module "key_vault" {
  source = "../../modules/key_vault"
  
  name                = "${local.name_prefix}-kv"
  resource_group_name = module.resource_group.name
  location           = module.resource_group.location
  subnet_id          = module.networking.subnet_ids["app"]
  tags               = local.common_tags

  depends_on = [module.networking]
}

# App Service Module
module "app_service" {
  source = "../../modules/app_service"
  
  name                = "${local.name_prefix}-app"
  resource_group_name = module.resource_group.name
  location           = module.resource_group.location
  subnet_id          = module.networking.subnet_ids["app"]
  key_vault_id       = module.key_vault.id
  sku_name           = var.environment == "prod" ? "P1v2" : "B1"
  tags               = local.common_tags

  depends_on = [module.key_vault]
}

# Database Module
module "database" {
  source = "../../modules/database"
  
  name                = "${local.name_prefix}-db"
  resource_group_name = module.resource_group.name
  location           = module.resource_group.location
  subnet_id          = module.networking.subnet_ids["db"]
  key_vault_id       = module.key_vault.id
  sku_name           = var.environment == "prod" ? "GP_Gen5_2" : "B_Gen5_1"
  tags               = local.common_tags

  depends_on = [module.key_vault]
}

# Monitoring Module
module "monitoring" {
  source = "../../modules/monitoring"
  
  name                = "${local.name_prefix}-monitor"
  resource_group_name = module.resource_group.name
  location           = module.resource_group.location
  app_service_id     = module.app_service.id
  database_id        = module.database.id
  tags               = local.common_tags

  depends_on = [
    module.app_service,
    module.database
  ]
}