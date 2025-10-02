# ACR Outputs
output "acr_id" {
  description = "The ID of the Container Registry"
  value       = azurerm_container_registry.acr.id
}

output "acr_login_server" {
  description = "The login server URL for the Container Registry"
  value       = azurerm_container_registry.acr.login_server
}

output "acr_admin_username" {
  description = "The admin username for the Container Registry (if enabled)"
  value       = var.acr_config.admin_enabled ? azurerm_container_registry.acr.admin_username : null
  sensitive   = true
}

output "acr_admin_password" {
  description = "The admin password for the Container Registry (if enabled)"
  value       = var.acr_config.admin_enabled ? azurerm_container_registry.acr.admin_password : null
  sensitive   = true
}

# AKS Outputs
output "aks_id" {
  description = "The ID of the Kubernetes Managed Cluster"
  value       = azurerm_kubernetes_cluster.aks.id
}

output "aks_fqdn" {
  description = "The FQDN of the Azure Kubernetes Managed Cluster"
  value       = azurerm_kubernetes_cluster.aks.fqdn
}

output "aks_private_fqdn" {
  description = "The private FQDN of the Azure Kubernetes Managed Cluster"
  value       = azurerm_kubernetes_cluster.aks.private_fqdn
}

output "aks_kube_config" {
  description = "Raw Kubernetes config for connecting to the cluster"
  value       = azurerm_kubernetes_cluster.aks.kube_config_raw
  sensitive   = true
}

output "aks_node_resource_group" {
  description = "The auto-generated Resource Group which contains the resources for this Managed Kubernetes Cluster"
  value       = azurerm_kubernetes_cluster.aks.node_resource_group
}

output "aks_kubelet_identity" {
  description = "The User Assigned Identity used by the Kubelet"
  value       = azurerm_kubernetes_cluster.aks.kubelet_identity
  sensitive   = true
}

output "aks_identity" {
  description = "The identity used for the Kubernetes Cluster"
  value       = azurerm_kubernetes_cluster.aks.identity
  sensitive   = true
}

# Node Pool Information
output "default_node_pool" {
  description = "Information about the default node pool"
  value = {
    name       = azurerm_kubernetes_cluster.aks.default_node_pool[0].name
    node_count = azurerm_kubernetes_cluster.aks.default_node_pool[0].node_count
    vm_size    = azurerm_kubernetes_cluster.aks.default_node_pool[0].vm_size
  }
}

output "additional_node_pools" {
  description = "Information about additional node pools"
  value = {
    for name, pool in var.aks_config.node_pools : name => {
      name       = name
      node_count = pool.node_count
      vm_size    = pool.vm_size
    }
  }
}

# Network Information
output "network_profile" {
  description = "Network configuration of the cluster"
  value = {
    network_plugin = azurerm_kubernetes_cluster.aks.network_profile[0].network_plugin
    network_policy = azurerm_kubernetes_cluster.aks.network_profile[0].network_policy
    service_cidr   = azurerm_kubernetes_cluster.aks.network_profile[0].service_cidr
    dns_service_ip = azurerm_kubernetes_cluster.aks.network_profile[0].dns_service_ip
    pod_cidr      = azurerm_kubernetes_cluster.aks.network_profile[0].pod_cidr
  }
}