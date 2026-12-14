output "acr_id" {
  description = "Container Registry ID"
  value       = azurerm_container_registry.this.id
}

output "name" {
  description = "Container Registry name"
  value       = azurerm_container_registry.this.name
}

output "login_server" {
  description = "Container Registry login server"
  value       = azurerm_container_registry.this.login_server
}