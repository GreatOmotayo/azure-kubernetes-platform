terraform {
  required_version = ">= 1.9.0"

  required_providers {
    grafana = {
      source  = "grafana/grafana"
      version = "~> 4.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-tfstate"
    storage_account_name = "omotayotfstate"
    container_name       = "tf-state"
    key                  = "aks-grafana.tfstate"
    use_oidc             = true
    use_azuread_auth     = true
  }
}

provider "grafana" {
  url  = data.terraform_remote_state.aks_container_platform.outputs.grafana_endpoint
  auth = var.grafana_auth_token
}