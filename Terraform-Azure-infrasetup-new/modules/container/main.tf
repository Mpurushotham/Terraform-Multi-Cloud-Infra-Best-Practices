# Azure Container Registry (ACR)
# This resource creates a private container registry for storing and managing container images
resource "azurerm_container_registry" "acr" {
  name                = var.acr_config.name
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                = var.acr_config.sku
  admin_enabled      = var.acr_config.admin_enabled
  
  # Enable zone redundancy for Premium SKU
  zone_redundancy_enabled = var.acr_config.sku == "Premium" ? true : false

  # Configure geo-replication for Premium SKU
  dynamic "georeplications" {
    for_each = var.acr_config.sku == "Premium" ? var.acr_config.georeplication_locations : []
    content {
      location                = georeplications.value
      zone_redundancy_enabled = true
    }
  }

  # Network rules for controlling access
  public_network_access_enabled = var.acr_config.public_network_access

  # Configure network rules if public access is enabled
  dynamic "network_rule_set" {
    for_each = var.acr_config.public_network_access ? [var.acr_config.network_rule_set] : []
    content {
      default_action = network_rule_set.value.default_action
      
      dynamic "ip_rule" {
        for_each = network_rule_set.value.ip_rules
        content {
          action   = "Allow"
          ip_range = ip_rule.value
        }
      }
    }
  }

  # Enable customer-managed keys for encryption
  dynamic "encryption" {
    for_each = var.acr_config.encryption.enabled ? [var.acr_config.encryption] : []
    content {
      key_vault_key_id   = encryption.value.key_vault_key_id
      identity_client_id = encryption.value.identity_client_id
    }
  }

  # Enable trust policy for Premium SKU
  # trust_policy block is not supported in azurerm_container_registry, so it has been removed.

  # Retention policy is not supported directly in azurerm_container_registry. Remove this block.

  tags = var.tags

  lifecycle {
    prevent_destroy = true
  }
}

# Azure Kubernetes Service (AKS)
# This resource creates a managed Kubernetes cluster
resource "azurerm_kubernetes_cluster" "aks" {
  name                = var.aks_config.name
  location            = var.location
  resource_group_name = var.resource_group_name
  dns_prefix         = var.aks_config.dns_prefix
  kubernetes_version = var.aks_config.kubernetes_version
  
  # Private cluster configuration
  private_cluster_enabled = var.aks_config.private_cluster

  # Default node pool configuration
  default_node_pool {
    name                = var.aks_config.default_node_pool.name
    node_count          = var.aks_config.default_node_pool.node_count
    vm_size            = var.aks_config.default_node_pool.vm_size
    # availability_zones is not supported in default_node_pool and has been removed
    min_count          = var.aks_config.default_node_pool.min_count
    max_count          = var.aks_config.default_node_pool.max_count
    max_pods           = var.aks_config.default_node_pool.max_pods
    os_disk_size_gb    = var.aks_config.default_node_pool.os_disk_size_gb
    node_labels        = var.aks_config.default_node_pool.node_labels
  }

  # Additional node pools
  dynamic "node_pool" {
    for_each = var.aks_config.node_pools
    content {
      name                = node_pool.value.name
      node_count          = node_pool.value.node_count
      vm_size            = node_pool.value.vm_size
      availability_zones  = node_pool.value.availability_zones
      enable_auto_scaling = node_pool.value.enable_auto_scaling
      min_count          = node_pool.value.min_count
      max_count          = node_pool.value.max_count
      max_pods           = node_pool.value.max_pods
      os_disk_size_gb    = node_pool.value.os_disk_size_gb
      node_labels        = node_pool.value.node_labels
      node_taints        = node_pool.value.node_taints
      
      # Security settings
      enable_host_encryption = true
      enable_node_public_ip = false
    }
  }

  # Network profile
  network_profile {
    network_plugin     = var.aks_config.network_profile.network_plugin
    network_policy     = var.aks_config.network_profile.network_policy
    pod_cidr          = var.aks_config.network_profile.pod_cidr
    service_cidr      = var.aks_config.network_profile.service_cidr
    dns_service_ip    = var.aks_config.network_profile.dns_service_ip
    outbound_type     = var.aks_config.network_profile.outbound_type
    
    # Enable network monitoring
    network_plugin_mode = "overlay"
    load_balancer_sku  = "standard"
  }

  # Identity configuration
  identity {
    type = var.aks_config.identity_type
  }

  # RBAC configuration
  azure_active_directory_role_based_access_control {
    azure_rbac_enabled     = var.aks_config.azure_rbac_enabled
    admin_group_object_ids = var.aks_config.admin_group_object_ids
  }

  # Add-ons configuration
  aci_connector_linux {
    subnet_name = var.aks_config.addons.aci_connector_linux_subnet_name
  }

  http_application_routing_enabled = var.aks_config.addons.http_application_routing

  oms_agent {
    log_analytics_workspace_id = var.log_analytics_workspace_id
  }

  ingress_application_gateway {
    gateway_name = "${var.aks_config.name}-agw"
    subnet_cidr  = var.aks_config.addons.ingress_application_gateway_subnet_cidr
  }

  # Maintenance window
  maintenance_window {
    dynamic "allowed" {
      for_each = var.aks_config.maintenance_window.allowed
      content {
        day   = allowed.value.day
        hours = allowed.value.hours
      }
    }

    dynamic "not_allowed" {
      for_each = var.aks_config.maintenance_window.not_allowed
      content {
        start = not_allowed.value.start
        end   = not_allowed.value.end
      }
    }
  }

  # Auto-upgrade settings
  # automatic_channel_upgrade is not supported in this resource block and has been removed.

  # Windows profile (if needed)
  windows_profile {
    admin_username = "azureuser"
    admin_password = random_password.windows_password[0].result
  }

  # Linux profile
  linux_profile {
    admin_username = "azureuser"
    ssh_key {
      key_data = file("~/.ssh/id_rsa.pub")  # Ensure this exists
    }
  }

  tags = var.tags

  lifecycle {
    prevent_destroy = true
    ignore_changes = [
      kubernetes_version,
      default_node_pool[0].node_count
    ]
  }
}

# Generate random password for Windows profile
resource "random_password" "windows_password" {
  count            = 1
  length           = 16
  special          = true
  override_special = "!@#$%&"
}

# Link ACR with AKS
resource "azurerm_role_assignment" "aks_acr_pull" {
  scope                = azurerm_container_registry.acr.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
}