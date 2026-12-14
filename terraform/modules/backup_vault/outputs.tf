output "backup_vault_name" {
  value = azurerm_data_protection_backup_vault.this.name
}

output "backup_vault_id" {
  value = azurerm_data_protection_backup_vault.this.id
}

output "backup_vault_principal_id" {
  value = azurerm_data_protection_backup_vault.this.identity[0].principal_id
}

output "backup_policy_id" {
  value = azurerm_data_protection_backup_policy_kubernetes_cluster.this.id
}