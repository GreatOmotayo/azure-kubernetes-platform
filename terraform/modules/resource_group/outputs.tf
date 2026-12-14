output "resource_group_name" {
  description = "Resource Group name"
  value       = azurerm_resource_group.this.name
}

output "snapshot_resource_group_name" {
  description = "Snapshot Resource Group name"
  value       = azurerm_resource_group.aks_backup_snapshots.name
}

output "id" {
  description = "Resource group ID"
  value       = azurerm_resource_group.this.id
}

output "snapshot_resource_group_id" {
  description = "Snapshot Resource Group ID"
  value       = azurerm_resource_group.aks_backup_snapshots.id
}

output "location" {
  description = "Resource Group Location"
  value       = azurerm_resource_group.this.location
}