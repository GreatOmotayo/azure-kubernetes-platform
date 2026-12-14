resource "azurerm_monitor_action_group" "this" {
  name                = "aks-${var.environment}-action-group"
  resource_group_name = var.resource_group_name
  short_name          = "aks-ag"
  location            = "East US"

  email_receiver {
    name                    = "aks-${var.environment}-email-receiver"
    email_address           = var.alert_email_address
    use_common_alert_schema = true
  }

  tags = var.tags
}