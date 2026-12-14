resource "azurerm_monitor_data_collection_endpoint" "this" {
  name                = var.data_collection_endpoint_name
  resource_group_name = var.resource_group_name
  location            = var.location
  kind                = var.data_collection_kind
  tags                = var.tags
}

resource "azurerm_monitor_data_collection_rule" "this" {
  name                        = var.data_collection_rule_name
  resource_group_name         = var.resource_group_name
  location                    = var.location
  data_collection_endpoint_id = azurerm_monitor_data_collection_endpoint.this.id
  kind                        = var.data_collection_kind
  data_sources {
    prometheus_forwarder {
      streams = ["Microsoft-PrometheusMetrics"]
      name    = "prometheus-forwarder"
    }
  }
  data_flow {
    streams      = ["Microsoft-PrometheusMetrics"]
    destinations = ["prometheus-workspace"]
  }

  destinations {
    monitor_account {
      name               = "prometheus-workspace"
      monitor_account_id = var.monitor_workspace_id
    }
  }
  tags        = var.tags
  description = "Collect AKS managed Prometheus metrics"
}

resource "azurerm_monitor_data_collection_rule" "container_insights" {
  name                = var.data_collection_rule_name_for_log_analytics
  resource_group_name = var.resource_group_name
  location            = var.location
  kind                = "Linux"

  description = "DCR for Azure Monitor Container Insights"

  destinations {
    log_analytics {
      name                  = "ciworkspace"
      workspace_resource_id = var.log_analytics_workspace_id
    }
  }

  data_flow {
    streams = [
      "Microsoft-ContainerLogV2",
      "Microsoft-KubeEvents",
      "Microsoft-KubePodInventory",
      "Microsoft-KubeNodeInventory"
    ]
    destinations = ["ciworkspace"]
  }

  data_sources {
    extension {
      name           = "ContainerInsightsExtension"
      extension_name = "ContainerInsights"
      streams = [
        "Microsoft-ContainerLogV2",
        "Microsoft-KubeEvents",
        "Microsoft-KubePodInventory",
        "Microsoft-KubeNodeInventory"
      ]

      extension_json = jsonencode({
        dataCollectionSettings = {
          interval               = "1m"
          namespaceFilteringMode = "Exclude"
          namespaces             = ["kube-system", "gatekeeper-system"]
          enableContainerLogV2   = true
        }
      })
    }
  }
}
