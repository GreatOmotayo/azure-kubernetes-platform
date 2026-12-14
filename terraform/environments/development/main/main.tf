data "azurerm_client_config" "current" {}

module "resource_group" {
  source = "../../../modules/resource_group"

  resource_group_name          = "rg-aks-kubernetes-development"
  snapshot_resource_group_name = "rg-aks-backup-snapshots"
  location                     = var.location
  tags                         = var.project_tags
}

module "network" {
  source = "../../../modules/network"

  resource_group_name = module.resource_group.resource_group_name
  location            = var.location

  vnet_name                   = "vnet-aks-kubernetes-development"
  address_space               = ["10.10.0.0/16"]
  aks_subnet_name             = "snet-aks"
  aks_subnet_address_prefixes = ["10.10.0.0/20"]
  tags                        = var.project_tags
  depends_on                  = [module.resource_group]
}

module "acr" {
  source              = "../../../modules/acr"
  resource_group_name = module.resource_group.resource_group_name
  location            = var.location
  sku                 = "Standard"
  name                = "acrakskubernetesdev"
  tags                = var.project_tags
}

module "identity" {
  source              = "../../../modules/identity"
  resource_group_name = module.resource_group.resource_group_name
  location            = var.location
  name                = "id-aks-kubernetes-development"
  tags                = var.project_tags
}

module "aks" {
  source                     = "../../../modules/aks"
  name                       = "aks-kubernetes-development"
  location                   = var.location
  resource_group_name        = module.resource_group.resource_group_name
  subnet_id                  = module.network.aks_subnet_id
  dns_prefix                 = "aks-kubernetes-development"
  cluster_identity_id        = module.identity.id
  log_analytics_workspace_id = module.log_analytics.law-id
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  system_node_count          = 1
  user_node_count            = 1
  tags                       = var.project_tags
  depends_on                 = [module.network]
  # configuration_settings = {
  #   "configuration.backupStorageLocation.bucket"                   = module.storage.storage_container_name
  #   "configuration.backupStorageLocation.config.storageAccount"    = module.storage.storage_account_name
  #   "configuration.backupStorageLocation.config.resourceGroup"     = module.resource_group.resource_group_name
  #   "configuration.backupStorageLocation.config.subscriptionId"    = data.azurerm_client_config.current.subscription_id
  #   "configuration.backupStorageLocation.config.storageAccountURI" = module.storage.storage_account_uri
  #   "configuration.backupStorageLocation.config.useAAD"            = "true"
  #   "credentials.tenantId"                                         = data.azurerm_client_config.current.tenant_id
  # }
}

module "key_vault" {
  source              = "../../../modules/key-vault"
  name                = "kvakskubernetesdev"
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  tags                = var.project_tags
}

module "log_analytics" {
  source              = "../../../modules/log_analytics"
  law_name            = "aks-log-analytics"
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  tags                = var.project_tags
}

module "application_insight" {
  source              = "../../../modules/app_insight"
  app_insight_name    = "aks-app-insight"
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  workspace_id        = module.log_analytics.law-id
  tags                = var.project_tags
}


module "monitor_workspace" {
  source                 = "../../../modules/monitor_workspace"
  monitor_workspace_name = "aks-monitor-workspace"
  resource_group_name    = module.resource_group.resource_group_name
  location               = var.location
  tags                   = var.project_tags
}

module "grafana" {
  source               = "../../../modules/grafana"
  grafana_name         = "aks-grafana"
  resource_group_name  = module.resource_group.resource_group_name
  location             = var.location
  grafana_version      = "12"
  tags                 = var.project_tags
  monitor_workspace_id = module.monitor_workspace.monitor_workspace_id
}

module "data_collection" {
  source                                      = "../../../modules/data_collection"
  data_collection_endpoint_name               = "aks-data-collection-endpoint"
  data_collection_rule_name                   = "aks-data-collection-rule"
  data_collection_rule_name_for_log_analytics = "aks-data-collection-rule-for-log-analytics"
  log_analytics_workspace_id                  = module.log_analytics.law-id
  resource_group_name                         = module.resource_group.resource_group_name
  location                                    = var.location
  data_collection_kind                        = "Linux"
  monitor_workspace_id                        = module.monitor_workspace.monitor_workspace_id
  tags                                        = var.project_tags
}

module "alerting" {
  source                     = "../../../modules/alerting"
  environment                = var.environment
  alert_email_address        = var.alert_email_address
  resource_group_name        = module.resource_group.resource_group_name
  azure_monitor_workspace_id = module.monitor_workspace.monitor_workspace_id
  log_analytics_workspace_resource_id = module.log_analytics.law-id
  cluster_name               = module.aks.name
  location                   = var.location
  tags                       = var.project_tags
}

module "dns_zone" {
  source              = "../../../modules/dns_zone"
  resource_group_name = module.resource_group.resource_group_name
  virtual_network_id  = module.network.vnet_id
}

module "postgresql" {
  source = "../../../modules/postgres"

  name                = "psql-ecommerce-development"
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name

  delegated_subnet_id = module.network.postgresql_subnet_id
  private_dns_zone_id = module.dns_zone.postgresql_private_dns_zone_id

  administrator_login    = "ecommerceadmin"
  administrator_password = var.postgresql_admin_password

  postgresql_version = "16"
  sku_name            = "B_Standard_B1ms"
  storage_mb          = 32768

  depends_on = [
    module.network,
    module.dns_zone
  ]
}

resource "azurerm_monitor_data_collection_rule_association" "this" {
  name                    = "aks-data-collection-rule-association"
  target_resource_id      = module.aks.id
  data_collection_rule_id = module.data_collection.data_collection_rule_id
  description             = "Connect AKS Prometheus metrics collection to Azure Monitor workspace"
}


resource "azurerm_monitor_data_collection_rule_association" "container_insights" {
  name                    = "ContainerInsightsExtension"
  target_resource_id      = module.aks.id
  data_collection_rule_id = module.data_collection.data_collection_rule_id_for_log_analytics

  description = "Association of Container Insights DCR with AKS"
}


resource "azurerm_federated_identity_credential" "application" {
  name                      = "fic-aks-application"
  user_assigned_identity_id = module.identity.id
  issuer                    = module.aks.oidc_issuer_url
  subject                   = "system:serviceaccount:${var.environment}:application"
   
  audience = ["api://AzureADTokenExchange"]
}

resource "azurerm_role_assignment" "grafana_monitoring_reader" {
  scope                = module.monitor_workspace.monitor_workspace_id
  role_definition_name = "Monitoring Data Reader"
  principal_id         = module.grafana.grafana_principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "grafana_log_analytics_reader" {
  scope              = module.log_analytics.law-id
  role_definition_name = "Monitoring Reader"
  principal_id       = module.grafana.grafana_principal_id
  principal_type     = "ServicePrincipal"
}

resource "azurerm_role_assignment" "aks_acr_pull" {
  scope                = module.acr.acr_id
  role_definition_name = "AcrPull"
  principal_id         = module.aks.kubelet_identity_object_id
}

resource "azurerm_role_assignment" "cluster_administrator" {
  scope                = module.aks.id
  role_definition_name = "Azure Kubernetes Service RBAC Cluster Admin"
  principal_id         = var.user_principal_id
}

resource "azurerm_role_assignment" "key_vault_user" {
  scope                = module.key_vault.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = module.identity.principal_id
}

resource "azurerm_role_assignment" "key_vault_officer" {
  scope                = module.key_vault.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = var.user_principal_id
}

resource "azurerm_key_vault_secret" "application_secret" {
  name         = "application-secrets"
  value        = "supersecretvalue"
  key_vault_id = module.key_vault.id
  depends_on   = [azurerm_role_assignment.key_vault_officer]
}

resource "azurerm_key_vault_secret" "app_connection_string" {
  name         = "APPLICATION-CONNECTION-STRING"
  value        = module.application_insight.app-insight-connection-string
  key_vault_id = module.key_vault.id
  depends_on   = [azurerm_role_assignment.key_vault_officer, module.application_insight]
}

# Save the PostgreSQL hostname in Key Vault for use by applications
resource "azurerm_key_vault_secret" "postgresql_hostname" {
  name         = "POSTGRESQL-HOSTNAME"
  value        = module.postgresql.fully_qualified_domain_name
  key_vault_id = module.key_vault.id
  depends_on   = [azurerm_role_assignment.key_vault_officer, module.postgresql]
}

# Save the PostgreSQL hostname in Key Vault for use by applications
resource "azurerm_key_vault_secret" "postgresql_password" {
  name         = "POSTGRESQL-USER-PASSWORD"
  value        = var.postgresql_user_password
  key_vault_id = module.key_vault.id
  depends_on   = [azurerm_role_assignment.key_vault_officer, module.postgresql]
}

# AKS cluster identity can create and manage snapshots
resource "azurerm_role_assignment" "aks_snapshot_contributor" {
  scope                = module.resource_group.snapshot_resource_group_id
  role_definition_name = "Contributor"
  principal_id         = module.identity.principal_id
}

resource "azurerm_role_assignment" "grafana_admin" {
  scope                = module.grafana.grafana_id
  role_definition_name = "Grafana Admin"
  principal_id         = var.group_principal_id
}