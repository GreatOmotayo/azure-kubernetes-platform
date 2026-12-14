output "server_id" {
  description = "PostgreSQL Flexible Server resource ID"
  value       = azurerm_postgresql_flexible_server.this.id
}

output "server_name" {
  description = "PostgreSQL Flexible Server name"
  value       = azurerm_postgresql_flexible_server.this.name
}

output "fully_qualified_domain_name" {
  description = "PostgreSQL server hostname"
  value       = azurerm_postgresql_flexible_server.this.fqdn
}