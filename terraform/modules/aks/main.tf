resource "azurerm_kubernetes_cluster" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  dns_prefix          = var.dns_prefix

  kubernetes_version = var.kubernetes_version
  sku_tier           = "Standard"

  oidc_issuer_enabled       = true
  workload_identity_enabled = true

  identity {
    type = "UserAssigned"
    identity_ids = [
      var.cluster_identity_id
    ]
  }

  default_node_pool {
    name                         = "system"
    vm_size                      = var.system_vm_size
    node_count                   = var.system_node_count
    vnet_subnet_id               = var.subnet_id
    type                         = "VirtualMachineScaleSets"
    only_critical_addons_enabled = true
  }

  network_profile {
    network_plugin      = "azure"
    network_plugin_mode = "overlay"
    network_policy      = "calico"
    load_balancer_sku   = "standard"
    outbound_type       = "loadBalancer"
  }

  oms_agent {
    log_analytics_workspace_id      = var.log_analytics_workspace_id
    msi_auth_for_monitoring_enabled = true
  }

  node_provisioning_profile {
    mode = "Manual"
  }


  key_vault_secrets_provider {
    secret_rotation_enabled  = true
    secret_rotation_interval = "2m"
  }

  azure_active_directory_role_based_access_control {
    tenant_id          = var.tenant_id
    azure_rbac_enabled = true
  }

  monitor_metrics {
    annotations_allowed = null
    labels_allowed      = null
  }

  tags = var.tags
}

resource "azurerm_kubernetes_cluster_node_pool" "user" {
  name                  = "user"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.this.id
  vm_size               = var.user_vm_size
  node_count            = var.user_node_count
  vnet_subnet_id        = var.subnet_id
  mode                  = "User"
  auto_scaling_enabled  = true
  min_count             = var.user_min_count
  max_count             = var.user_max_count
  lifecycle {
    ignore_changes = [node_count]
  }
  node_labels = {
    workload = "application"
  }
  tags = var.tags
}

# resource "azurerm_kubernetes_cluster_node_pool" "gpu" {
#   name                  = "gpuai"
#   kubernetes_cluster_id = azurerm_kubernetes_cluster.this.id
#   vm_size               = var.gpu_vm_size
#   node_count            = var.gpu_node_count
#   vnet_subnet_id        = var.subnet_id
#   mode                  = "User"
#   auto_scaling_enabled  = true
#   min_count             = var.gpu_min_count
#   max_count             = var.gpu_max_count
#   node_taints = ["sku=gpu:NoSchedule"]
#   lifecycle {
#     ignore_changes = [node_count]
#   }
#   node_labels = {
#     workload = "ai"
#     accelerator = "nvidia-t4"
#   }
#   tags = var.tags
# }

# resource "azurerm_kubernetes_cluster_extension" "this" {
#   name                   = "aks-backup"
#   cluster_id             = azurerm_kubernetes_cluster.this.id
#   extension_type         = "Microsoft.DataProtection.Kubernetes"
#   configuration_settings = var.configuration_settings
# }