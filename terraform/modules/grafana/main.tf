resource "azurerm_dashboard_grafana" "this" {
  name                = var.grafana_name
  resource_group_name = var.resource_group_name
  location            = var.location

  grafana_major_version = var.grafana_version
  identity {
    type = "SystemAssigned"
  }
  azure_monitor_workspace_integrations {
    resource_id = var.monitor_workspace_id
  }
  tags = var.tags

}