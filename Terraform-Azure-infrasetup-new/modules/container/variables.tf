# Common Variables
variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region where resources will be created"
  type        = string
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}

# ACR Variables
variable "acr_config" {
  description = "Configuration for Azure Container Registry"
  type = object({
    name                     = string
    sku                      = string
    admin_enabled            = bool
    georeplication_locations = list(string)
    # Network & Security settings
    public_network_access    = bool
    network_rule_set = object({
      default_action = string
      ip_rules       = list(string)
    })
    # Encryption settings
    encryption = object({
      enabled            = bool
      identity_client_id = string
      key_vault_key_id   = string
    })
  })
}

# AKS Variables
variable "aks_config" {
  description = "Configuration for Azure Kubernetes Service"
  type = object({
    name                = string
    kubernetes_version  = string
    dns_prefix         = string
    private_cluster    = bool

    # Default node pool configuration
    default_node_pool = object({
      name                = string
      node_count          = number
      vm_size            = string
      availability_zones  = list(string)
      enable_auto_scaling = bool
      min_count          = number
      max_count          = number
      max_pods           = number
      os_disk_size_gb    = number
      node_labels        = map(string)
      node_taints        = list(string)
    })

    # Additional node pools
    node_pools = map(object({
      name                = string
      node_count          = number
      vm_size            = string
      availability_zones  = list(string)
      enable_auto_scaling = bool
      min_count          = number
      max_count          = number
      max_pods           = number
      os_disk_size_gb    = number
      node_labels        = map(string)
      node_taints        = list(string)
    }))

    # Network configuration
    network_profile = object({
      network_plugin     = string
      network_policy     = string
      pod_cidr          = string
      service_cidr      = string
      dns_service_ip    = string
      docker_bridge_cidr = string
      outbound_type     = string
    })

    # Identity and RBAC
    identity_type           = string
    admin_group_object_ids = list(string)
    azure_rbac_enabled     = bool

    # Add-ons
    addons = object({
      aci_connector_linux    = bool
      azure_policy          = bool
      http_application_routing = bool
      oms_agent            = bool
      ingress_application_gateway = bool
    })

    # Maintenance window
    maintenance_window = object({
      allowed = list(object({
        day   = string
        hours = list(number)
      }))
      not_allowed = list(object({
        start = string
        end   = string
      }))
    })
  })
}

# Monitoring Variables
variable "log_analytics_workspace_id" {
  description = "ID of the Log Analytics workspace for container monitoring"
  type        = string
}