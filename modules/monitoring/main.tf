# Log Analytics Workspace
resource "azurerm_log_analytics_workspace" "main" {
  name                = "${var.environment}-log-analytics"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                = "PerGB2018"
  retention_in_days   = var.retention_in_days
  tags                = var.tags
}

# Application Insights
resource "azurerm_application_insights" "main" {
  name                = "${var.environment}-app-insights"
  location            = var.location
  resource_group_name = var.resource_group_name
  application_type    = "web"
  workspace_id        = azurerm_log_analytics_workspace.main.id
  tags                = var.tags
}

# Action Group for Alerts
resource "azurerm_monitor_action_group" "main" {
  name                = "${var.environment}-action-group"
  resource_group_name = var.resource_group_name
  short_name          = "alert"

  email_receiver {
    name          = "primary"
    email_address = var.alert_email
  }
}

# CPU Usage Alert
resource "azurerm_monitor_metric_alert" "cpu" {
  name                = "${var.environment}-cpu-alert"
  resource_group_name = var.resource_group_name
  scopes              = [var.vm_scale_set_id]
  description         = "Alert when CPU usage exceeds 80%"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachineScaleSets"
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  action {
    action_group_id = azurerm_monitor_action_group.main.id
  }
}

# Memory Usage Alert
resource "azurerm_monitor_metric_alert" "memory" {
  name                = "${var.environment}-memory-alert"
  resource_group_name = var.resource_group_name
  scopes              = [var.vm_scale_set_id]
  description         = "Alert when available memory is less than 20%"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachineScaleSets"
    metric_name      = "Available Memory Bytes"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = 20
  }

  action {
    action_group_id = azurerm_monitor_action_group.main.id
  }
}

# Diagnostic Settings
resource "azurerm_monitor_diagnostic_setting" "vm" {
  name                       = "${var.environment}-vm-diagnostics"
  target_resource_id        = var.vm_scale_set_id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id

  metric {
    category = "AllMetrics"
    enabled  = true
  }
}