resource "azurerm_resource_group" "this" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_resource_group" "aks_backup_snapshots" {
  name     = var.snapshot_resource_group_name
  location = var.location
  tags     = var.tags
}