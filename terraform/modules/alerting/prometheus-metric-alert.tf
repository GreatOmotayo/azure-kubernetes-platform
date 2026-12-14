resource "azurerm_monitor_alert_prometheus_rule_group" "aks_node_health" {
  name                = "aks-metrics-alerts"
  resource_group_name = var.resource_group_name
  location            = var.location
  cluster_name        = var.cluster_name

  description        = "AKS node health alert rules"
  rule_group_enabled = true
  interval           = "PT1M"

  # Scope must be the Azure Monitor Workspace
  # used by Managed Prometheus
  scopes = [
    var.azure_monitor_workspace_id
  ]

  rule {
    alert    = "KubernetesNodeNotReady"
    enabled  = true
    severity = 1
    for      = "PT5M"

    expression = <<-PROMQL
      kube_node_status_condition{
        condition="Ready",
        status="true"
      } == 0
    PROMQL

    annotations = {
      summary     = "Kubernetes node is NotReady"
      description = "An AKS node has remained NotReady for more than 5 minutes."
    }

    labels = {
      environment = var.environment
      team        = "platform"
    }

    action {
      action_group_id = azurerm_monitor_action_group.this.id
    }

    alert_resolution {
      auto_resolved   = true
      time_to_resolve = "PT5M"
    }
  }


  rule {
    alert    = "KubernetesPodCrashLooping"
    enabled  = true
    severity = 2
    for      = "PT5M"

    expression = <<-PROMQL
        kube_pod_container_status_waiting_reason{
            namespace="${var.environment}",
            reason="CrashLoopBackOff"
        } == 1
    PROMQL

    annotations = {
      summary     = "Kubernetes container is crash looping"
      description = "A container in the ${var.environment} namespace has remained in CrashLoopBackOff for 5 minutes."
    }

    labels = {
      environment = var.environment
      team        = "platform"
    }

    action {
      action_group_id = azurerm_monitor_action_group.this.id
    }

    alert_resolution {
      auto_resolved   = true
      time_to_resolve = "PT5M"
    }
  }
  rule {
    alert    = "KubernetesDeploymentReplicasMismatch"
    enabled  = true
    severity = 2
    for      = "PT5M"

    expression = <<-PROMQL
        kube_deployment_spec_replicas{
            namespace="${var.environment}"
        }
        >
        kube_deployment_status_replicas_available{
            namespace="${var.environment}"
        }
    PROMQL

    annotations = {
      summary     = "Deployment has unavailable replicas"
      description = "A Deployment in the ${var.environment} namespace has had fewer available replicas than desired for 5 minutes."
    }

    labels = {
      environment = "${var.environment}"
      team        = "platform"
    }

    action {
      action_group_id = azurerm_monitor_action_group.this.id
    }

    alert_resolution {
      auto_resolved   = true
      time_to_resolve = "PT5M"
    }
  }
  rule {
    alert    = "KubernetesExcessivePodRestarts"
    enabled  = true
    severity = 2
    for      = "PT2M"

    expression = <<-PROMQL
        increase(
        kube_pod_container_status_restarts_total{
            namespace="${var.environment}"
        }[5m]
        ) > 3
    PROMQL

    annotations = {
      summary     = "Container is restarting repeatedly"
      description = "A container in the ${var.environment} namespace has restarted more than 3 times within 5 minutes."
    }

    labels = {
      environment = "${var.environment}"
      team        = "platform"
    }

    action {
      action_group_id = azurerm_monitor_action_group.this.id
    }

    alert_resolution {
      auto_resolved   = true
      time_to_resolve = "PT5M"
    }
  }
  rule {
    alert    = "KubernetesHighCPUThrottling"
    enabled  = true
    severity = 2
    for      = "PT10M"

    expression = <<-PROMQL
    (
      sum by (namespace, pod, container) (
        rate(container_cpu_cfs_throttled_periods_total{
            namespace="${var.environment}",
            container!=""
        }[5m])
      )
      /
      sum by (namespace, pod, container) (
        rate(container_cpu_cfs_periods_total{
          namespace="${var.environment}",
          container!=""
        }[5m])
      )
    ) * 100 > 25
  PROMQL

    annotations = {
      summary     = "High CPU throttling detected"
      description = "A container in the ${var.environment} namespace has experienced CPU throttling above 25% for 10 minutes."
    }

    labels = {
      environment = "${var.environment}"
      team        = "platform"
    }

    action {
      action_group_id = azurerm_monitor_action_group.this.id
    }

    alert_resolution {
      auto_resolved   = true
      time_to_resolve = "PT5M"
    }
  }

  rule {
    alert    = "KubernetesPodNotReady"
    enabled  = true
    severity = 2
    for      = "PT10M"

    expression = <<-PROMQL
        kube_pod_status_phase{
        namespace="${var.environment}",
        phase=~"Pending|Unknown"
        } == 1
    PROMQL

    annotations = {
      summary     = "Pod is not ready"
      description = "A Pod in the ${var.environment} namespace has remained Pending or Unknown for 10 minutes."
    }

    labels = {
      environment = "${var.environment}"
      team        = "platform"
    }

    action {
      action_group_id = azurerm_monitor_action_group.this.id
    }

    alert_resolution {
      auto_resolved   = true
      time_to_resolve = "PT5M"
    }
  }

}
