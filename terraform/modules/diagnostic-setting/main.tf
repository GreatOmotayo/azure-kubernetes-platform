resource "azurerm_monitor_diagnostic_setting" "aks_control_plane_audit" {
  name                       = "aks-control-plane-audit"
  target_resource_id         = var.aks_id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category = "kube-audit"
  }

  enabled_log {
    category = "kube-audit-admin"
  }
}