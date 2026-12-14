data "terraform_remote_state" "aks_container_platform" {
  backend = "azurerm"

  config = {
    resource_group_name  = "rg-tfstate"
    storage_account_name = "omotayotfstate"
    container_name       = "tf-state"
    key                  = "kubernetes-platform.tfstate"
    use_azuread_auth     = true
  }
}