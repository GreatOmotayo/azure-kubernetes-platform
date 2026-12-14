output "postgresql_private_dns_zone_id" {
  description = "Private DNS zone ID for PostgreSQL Flexible Server"
  value       = azurerm_private_dns_zone.postgresql.id
}

output "postgresql_private_dns_zone_name" {
  description = "Private DNS zone name for PostgreSQL Flexible Server"
  value       = azurerm_private_dns_zone.postgresql.name
}