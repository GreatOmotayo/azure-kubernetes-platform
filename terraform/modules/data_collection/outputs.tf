output "data_collection_endpoint_name" {
  value = azurerm_monitor_data_collection_endpoint.this.name
}

output "data_collection_rule_name" {
  value = azurerm_monitor_data_collection_rule.this.name
}

output "data_collection_rule_id" {
  value = azurerm_monitor_data_collection_rule.this.id
}

output "data_collection_rule_id_for_log_analytics" {
  value = azurerm_monitor_data_collection_rule.container_insights.id
}