# Environment Configuration
variable "environment" {
  description = "Environment name (dev, test, prod)"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "demo"
}

variable "location" {
  description = "Azure region for resource deployment"
  type        = string
  default     = "eastus2"
}

# Resource Sizing
variable "app_service_sku" {
  description = "SKU for App Service Plan"
  type = object({
    tier = string
    size = string
  })
  default = {
    tier = "Basic"
    size = "B1"
  }
}

variable "database_sku" {
  description = "SKU for Azure SQL Database"
  type = object({
    name     = string
    capacity = number
    tier     = string
    family   = string
  })
  default = {
    name     = "Basic"
    capacity = 5
    tier     = "Basic"
    family   = "Gen5"
  }
}

# Networking Configuration
variable "vnet_cidr" {
  description = "Address space for Virtual Network"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidrs" {
  description = "Address space for subnets"
  type        = map(string)
  default     = {
    web = "10.0.1.0/24"
    app = "10.0.2.0/24"
    db  = "10.0.3.0/24"
  }
}

# Security Configuration
variable "allowed_ip_ranges" {
  description = "IP ranges allowed to access resources"
  type        = list(string)
  default     = []  # Add your IP ranges here
}

# Monitoring Configuration
variable "log_retention_days" {
  description = "Number of days to retain logs"
  type        = number
  default     = 30
}

# Tags
variable "additional_tags" {
  description = "Additional tags to apply to all resources"
  type        = map(string)
  default     = {
    Owner       = "DevOps Team"
    CostCenter  = "IT-001"
    Application = "Demo App"
  }
}