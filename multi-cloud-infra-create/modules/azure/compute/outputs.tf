output "vmss_id" {
  description = "ID of the Virtual Machine Scale Set"
  value       = azurerm_linux_virtual_machine_scale_set.main.id
}

output "vmss_name" {
  description = "Name of the Virtual Machine Scale Set"
  value       = azurerm_linux_virtual_machine_scale_set.main.name
}

output "application_gateway_id" {
  description = "ID of the Application Gateway (if public LB enabled)"
  value       = var.load_balancer_type == "public" ? azurerm_application_gateway.main[0].id : null
}

output "internal_lb_id" {
  description = "ID of the Internal Load Balancer (if private LB enabled)"
  value       = var.load_balancer_type == "private" ? azurerm_lb.internal[0].id : null
}

output "aks_cluster_id" {
  description = "ID of the AKS cluster (if enabled)"
  value       = var.enable_aks ? azurerm_kubernetes_cluster.main[0].id : null
}

output "aks_cluster_name" {
  description = "Name of the AKS cluster (if enabled)"
  value       = var.enable_aks ? azurerm_kubernetes_cluster.main[0].name : null
}

output "aks_kube_config" {
  description = "Kube config for AKS cluster (if enabled)"
  value       = var.enable_aks ? azurerm_kubernetes_cluster.main[0].kube_config_raw : null
  sensitive   = true
}

output "log_analytics_workspace_id" {
  description = "ID of the Log Analytics workspace (if AKS enabled)"
  value       = var.enable_aks ? azurerm_log_analytics_workspace.main[0].id : null
}

output "vmss_identity_principal_id" {
  description = "Principal ID of the VMSS system-assigned identity"
  value       = azurerm_linux_virtual_machine_scale_set.main.identity[0].principal_id
}