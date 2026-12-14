output "grafana_name" {
  value = azurerm_dashboard_grafana.this.name
}

output "grafana_endpoint" {
  value = azurerm_dashboard_grafana.this.endpoint
}

output "grafana_principal_id" {
  value = azurerm_dashboard_grafana.this.identity[0].principal_id
}

output "grafana_id" {
  value = azurerm_dashboard_grafana.this.id
}