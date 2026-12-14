output "app-insight-name" {
  value = azurerm_application_insights.app_insight.name
}

output "app-insight-connection-string" {
  value = azurerm_application_insights.app_insight.connection_string
}

output "application_insights_resource_id" {
  value = azurerm_application_insights.app_insight.id
}
