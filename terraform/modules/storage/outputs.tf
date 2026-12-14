output "storage_account_name" {
  value = azurerm_storage_account.storage.name
}

output "storage_id" {
  value = azurerm_storage_account.storage.id
}

output "storage_container_name" {
  value = azurerm_storage_container.container.name
}

output "storage_account_uri" {
  value = azurerm_storage_account.storage.primary_blob_endpoint
}
