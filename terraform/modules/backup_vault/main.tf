resource "azurerm_data_protection_backup_vault" "this" {
  name                = "aks-backup-vault"
  resource_group_name = var.resource_group_name
  location            = var.location
  datastore_type      = "OperationalStore"
  redundancy          = "LocallyRedundant"
  tags                = var.tags

  identity {
    type = "SystemAssigned"
  }
}

resource "azurerm_data_protection_backup_policy_kubernetes_cluster" "this" {
  name                = "aks-backup-policy"
  resource_group_name = var.resource_group_name
  vault_name          = azurerm_data_protection_backup_vault.this.name

  backup_repeating_time_intervals = ["R/2026-11-09T03:00:00Z/P1D"]
  time_zone                       = "UTC"

  # keep each backup for seven days
  default_retention_rule {
    life_cycle {
      duration        = "P7D"
      data_store_type = "OperationalStore"
    }
  }
}
