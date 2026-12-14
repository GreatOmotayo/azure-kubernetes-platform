data "grafana_data_source" "prometheus" {
  name = "Managed_Prometheus_aks-monitor-workspace"
}

data "grafana_data_source" "azure_monitor" {
  name = "Azure Monitor"
}

resource "grafana_folder" "aks_operations" {
  title = "AKS Operations"
}

resource "grafana_folder" "ecommerce" {
  title = "Ecommerce Application Monitoring"
  uid   = "ecommerce-monitoring"
}

resource "grafana_dashboard" "aks_development_workloads" {
  folder = grafana_folder.aks_operations.uid

  config_json = jsonencode({
    uid           = "aks-development-workloads"
    title         = "AKS - Development - Workload Operations"
    description   = "Operational dashboard for AKS development workloads"
    schemaVersion = 39
    version       = 0
    editable      = true
    refresh       = "30s"
    timezone      = "browser"

    time = {
      from = "now-1h"
      to   = "now"
    }

    panels = [
      {
        id          = 1
        title       = "CPU Usage by Pod"
        type        = "timeseries"
        description = "Average CPU cores consumed by each pod over five minutes"

        datasource = {
          type = "prometheus"
          uid  = data.grafana_data_source.prometheus.uid
        }

        gridPos = {
          h = 9
          w = 24
          x = 0
          y = 0
        }

        fieldConfig = {
          defaults = {
            unit = "cores"
            min  = 0
          }
          overrides = []
        }

        options = {
          legend = {
            displayMode = "table"
            placement   = "bottom"
            showLegend  = true
          }

          tooltip = {
            mode = "multi"
            sort = "desc"
          }
        }

        targets = [
          {
            refId        = "A"
            editorMode   = "code"
            range        = true
            instant      = false
            legendFormat = "{{pod}}"

            expr = <<-PROMQL
              sum by (pod) (
                rate(
                  container_cpu_usage_seconds_total{
                    namespace="development",
                    container!=""
                  }[5m]
                )
              )
            PROMQL
          }
        ]
      },
      {
        id          = 2
        title       = "Memory Usage by Pod"
        type        = "timeseries"
        description = "Average memory usage by each pod over five minutes"

        datasource = {
          type = "prometheus"
          uid  = data.grafana_data_source.prometheus.uid
        }

        gridPos = {
          h = 9
          w = 24
          x = 0
          y = 9
        }

        fieldConfig = {
          defaults = {
            unit = "bytes"
            min  = 0
          }
          overrides = []
        }

        options = {
          legend = {
            displayMode = "table"
            placement   = "bottom"
            showLegend  = true
          }

          tooltip = {
            mode = "multi"
            sort = "desc"
          }
        }

        targets = [
          {
            refId        = "A"
            editorMode   = "code"
            range        = true
            instant      = false
            legendFormat = "{{pod}}"

            expr = <<-PROMQL
              sum by (pod) (
                container_memory_working_set_bytes{
                namespace="development",
                container!=""
                }
              )
            PROMQL
          }
        ]
      },
      {
        id          = 3
        title       = "Container Restarts by Pod"
        type        = "timeseries"
        description = "Number of container restarts by each pod over one hour"

        datasource = {
          type = "prometheus"
          uid  = data.grafana_data_source.prometheus.uid
        }

        gridPos = {
          h = 9
          w = 24
          x = 0
          y = 18
        }

        fieldConfig = {
          defaults = {
            unit = "num"
            min  = 0
          }
          overrides = []
        }

        options = {
          legend = {
            displayMode = "table"
            placement   = "bottom"
            showLegend  = true
          }

          tooltip = {
            mode = "multi"
            sort = "desc"
          }
        }

        targets = [
          {
            refId        = "A"
            editorMode   = "code"
            range        = true
            instant      = false
            legendFormat = "{{pod}}"

            expr = <<-PROMQL
              sum by (pod) (
                increase(
                  kube_pod_container_status_restarts_total{
                    namespace="development"
                  }[1h]
                )
              )
            PROMQL
          }
        ]
      },
      {
        id          = 4
        title       = "Container CPU Usage by Pod"
        type        = "timeseries"
        description = "CPU usage by each pod over one hour"

        datasource = {
          type = "prometheus"
          uid  = data.grafana_data_source.prometheus.uid
        }

        gridPos = {
          h = 9
          w = 24
          x = 0
          y = 27
        }

        fieldConfig = {
          defaults = {
            unit = "Percent (0–100)"
            min  = 0
          }
          overrides = []
        }

        options = {
          legend = {
            displayMode = "table"
            placement   = "bottom"
            showLegend  = true
          }

          tooltip = {
            mode = "multi"
            sort = "desc"
          }
        }

        targets = [
          {
            refId        = "A"
            editorMode   = "code"
            range        = true
            instant      = false
            legendFormat = "{{pod}}"

            expr = <<-PROMQL
              100 *
                sum by (pod) (
                  rate(
                    container_cpu_usage_seconds_total{
                      namespace="development",
                      container!=""
                    }[5m]
                  )
                )
                /
                sum by (pod) (
                  kube_pod_container_resource_requests{
                    namespace="development",
                    resource="cpu",
                    unit="core"
                  }
                )
            PROMQL
          }
        ]
      },
      {
        id          = 5
        title       = "Container Memory Usage by Pod"
        type        = "timeseries"
        description = "Memory usage by each pod over one hour"

        datasource = {
          type = "prometheus"
          uid  = data.grafana_data_source.prometheus.uid
        }

        gridPos = {
          h = 9
          w = 24
          x = 0
          y = 36
        }

        fieldConfig = {
          defaults = {
            unit = "Percent (0–100)"
            min  = 0
          }
          overrides = []
        }

        options = {
          legend = {
            displayMode = "table"
            placement   = "bottom"
            showLegend  = true
          }

          tooltip = {
            mode = "multi"
            sort = "desc"
          }
        }

        targets = [
          {
            refId        = "A"
            editorMode   = "code"
            range        = true
            instant      = false
            legendFormat = "{{pod}}"

            expr = <<-PROMQL
              100 *
                sum by (pod) (
                  container_memory_working_set_bytes{
                    namespace="development",
                    container!=""
                  }
                )
                /
                sum by (pod) (
                  kube_pod_container_resource_requests{
                    namespace="development",
                    resource="memory",
                    unit="byte"
                  }
                )
            PROMQL
          }
        ]
      },
      {
        id          = 6
        title       = "Pod Running Status"
        type        = "state-timeline"
        description = "Running status of each pod in the development namespace"

        datasource = {
          type = "prometheus"
          uid  = data.grafana_data_source.prometheus.uid
        }

        gridPos = {
          h = 9
          w = 24
          x = 0
          y = 45
        }

        fieldConfig = {
          defaults = {
            unit = "none"
            min  = 0
            max  = 1
          }
          overrides = []
        }

        options = {
          legend = {
            displayMode = "table"
            placement   = "bottom"
            showLegend  = true
          }

          tooltip = {
            mode = "multi"
            sort = "desc"
          }
        }

        targets = [
          {
            refId        = "A"
            editorMode   = "code"
            range        = true
            instant      = false
            legendFormat = "{{pod}}"

            expr = <<-PROMQL
              sum by (pod) (
                kube_pod_status_phase{
                  namespace="development",
                  phase="Running"
                }
              )
            PROMQL
          }
        ]
      },
      {
        id          = 7
        title       = "Pod Readiness Status"
        type        = "state-timeline"
        description = "Readiness status of each pod in the development namespace"

        datasource = {
          type = "prometheus"
          uid  = data.grafana_data_source.prometheus.uid
        }

        gridPos = {
          h = 9
          w = 24
          x = 0
          y = 54
        }

        fieldConfig = {
          defaults = {
            unit = "none"
            min  = 0
            max  = 1
          }
          overrides = []
        }

        options = {
          legend = {
            displayMode = "table"
            placement   = "bottom"
            showLegend  = true
          }

          tooltip = {
            mode = "multi"
            sort = "desc"
          }
        }

        targets = [
          {
            refId        = "A"
            editorMode   = "code"
            range        = true
            instant      = false
            legendFormat = "{{pod}}"

            expr = <<-PROMQL
              sum by (pod) (
                kube_pod_status_ready{
                  namespace="development",
                  condition="true"
                }
              )
            PROMQL
          }
        ]
      },
      {
        id          = 8
        title       = "CPU Throttling (%)"
        type        = "state-timeline"
        description = "Readiness status of each pod in the development namespace"

        datasource = {
          type = "prometheus"
          uid  = data.grafana_data_source.prometheus.uid
        }

        gridPos = {
          h = 9
          w = 24
          x = 0
          y = 63
        }

        fieldConfig = {
          defaults = {
            unit = "none"
            min  = 0
          }
          overrides = []
        }

        options = {
          legend = {
            displayMode = "table"
            placement   = "bottom"
            showLegend  = true
          }

          tooltip = {
            mode = "multi"
            sort = "desc"
          }
        }

        targets = [
          {
            refId        = "A"
            editorMode   = "code"
            range        = true
            instant      = false
            legendFormat = "{{pod}}"

            expr = <<-PROMQL
              100 *
                sum by (pod) (
                  rate(
                    container_cpu_cfs_throttled_periods_total{
                      namespace="development",
                      container!=""
                    }[5m]
                  )
                )
                /
                sum by (pod) (
                  rate(
                    container_cpu_cfs_periods_total{
                      namespace="development",
                      container!=""
                    }[5m]
                  )
                )
            PROMQL
          }
        ]
      }
    ]
  })
}

locals {
  ecommerce_panels = [
    {
      id    = 1
      title = "Request Volume by Microservice"
      query = <<-KQL
        AppRequests
        | where $__timeFilter(TimeGenerated)
        | summarize Requests = count()
            by bin(TimeGenerated, $__interval), AppRoleName
        | order by TimeGenerated asc
      KQL
      unit  = "short"
      x     = 0
      y     = 0
      w     = 12
      h     = 8
    },
    {
      id    = 2
      title = "P95 Request Latency by Microservice"
      query = <<-KQL
        AppRequests
        | where $__timeFilter(TimeGenerated)
        | summarize P95Latency = percentile(DurationMs, 95)
            by bin(TimeGenerated, $__interval), AppRoleName
        | order by TimeGenerated asc
      KQL
      unit  = "ms"
      x     = 12
      y     = 0
      w     = 12
      h     = 8
    },
    {
      id    = 3
      title = "HTTP 4xx Responses"
      query = <<-KQL
        AppRequests
        | where $__timeFilter(TimeGenerated)
        | where toint(ResultCode) between (400 .. 499)
        | summarize Errors = count()
            by bin(TimeGenerated, $__interval), AppRoleName
        | order by TimeGenerated asc
      KQL
      unit  = "short"
      x     = 0
      y     = 8
      w     = 12
      h     = 8
    },
    {
      id    = 4
      title = "HTTP 5xx Responses"
      query = <<-KQL
        AppRequests
        | where $__timeFilter(TimeGenerated)
        | where toint(ResultCode) between (500 .. 599)
        | summarize Errors = count()
            by bin(TimeGenerated, $__interval), AppRoleName
        | order by TimeGenerated asc
      KQL
      unit  = "short"
      x     = 12
      y     = 8
      w     = 12
      h     = 8
    },
    {
      id    = 5
      title = "Application Exceptions"
      query = <<-KQL
        AppExceptions
        | where $__timeFilter(TimeGenerated)
        | summarize Exceptions = count()
            by bin(TimeGenerated, $__interval), AppRoleName
        | order by TimeGenerated asc
      KQL
      unit  = "short"
      x     = 0
      y     = 16
      w     = 12
      h     = 8
    },
    {
      id    = 6
      title = "Dependency P95 Latency"
      query = <<-KQL
        AppDependencies
        | where $__timeFilter(TimeGenerated)
        | summarize P95Latency = percentile(DurationMs, 95)
            by bin(TimeGenerated, $__interval), AppRoleName
        | order by TimeGenerated asc
      KQL
      unit  = "ms"
      x     = 12
      y     = 16
      w     = 12
      h     = 8
    },
    {
      id    = 7
      title = "Average Request Latency by Microservice"
      query = <<-KQL
        AppRequests
        | where $__timeFilter(TimeGenerated)
        | summarize AverageLatencyMs = avg(DurationMs)
            by bin(TimeGenerated, $__interval), AppRoleName
        | order by TimeGenerated asc
      KQL
      unit  = "ms"
      x     = 0
      y     = 24
      w     = 12
      h     = 8
    },
    {
      id    = 8
      title = "Request Failure Rate by Microservice"
      query = <<-KQL
        AppRequests
        | where $__timeFilter(TimeGenerated)
        | summarize
            TotalRequests = count(),
            FailedRequests = countif(Success == false)
            by bin(TimeGenerated, $__interval), AppRoleName
        | extend FailureRate = round(
            100.0 * todouble(FailedRequests) / TotalRequests, 2
          )
        | project TimeGenerated, AppRoleName, FailureRate
        | order by TimeGenerated asc
      KQL
      unit  = "percent"
      x     = 12
      y     = 24
      w     = 12
      h     = 8
    },
    {
      id    = 9
      title = "HTTP 4xx Error Rate by Microservice"
      query = <<-KQL
        AppRequests
        | where $__timeFilter(TimeGenerated)
        | summarize
            TotalRequests = count(),
            ErrorRequests = countif(toint(ResultCode) between (400 .. 499))
            by bin(TimeGenerated, $__interval), AppRoleName
        | extend ErrorRate = round(
            100.0 * todouble(ErrorRequests) / TotalRequests, 2
          )
        | project TimeGenerated, AppRoleName, ErrorRate
        | order by TimeGenerated asc
      KQL
      unit  = "percent"
      x     = 0
      y     = 32
      w     = 12
      h     = 8
    },
    {
      id    = 10
      title = "HTTP 5xx Error Rate by Microservice"
      query = <<-KQL
        AppRequests
        | where $__timeFilter(TimeGenerated)
        | summarize
            TotalRequests = count(),
            ErrorRequests = countif(toint(ResultCode) between (500 .. 599))
            by bin(TimeGenerated, $__interval), AppRoleName
        | extend ErrorRate = round(
            100.0 * todouble(ErrorRequests) / TotalRequests, 2
          )
        | project TimeGenerated, AppRoleName, ErrorRate
        | order by TimeGenerated asc
      KQL
      unit  = "percent"
      x     = 12
      y     = 32
      w     = 12
      h     = 8
    }
  ]
}

resource "grafana_dashboard" "ecommerce_application" {
  folder      = grafana_folder.ecommerce.id
  config_json = jsonencode({
    uid           = "ecommerce-app-performance"
    title         = "Ecommerce - Application Performance"
    description   = "Application performance monitoring for ecommerce microservices"
    editable      = true
    timezone      = "browser"
    schemaVersion = 39
    version       = 1
    refresh       = "30s"

    time = {
      from = "now-1h"
      to   = "now"
    }

    panels = [
      for panel in local.ecommerce_panels : {
        id      = panel.id
        title   = panel.title
        type    = "timeseries"
        gridPos = {
          x = panel.x
          y = panel.y
          w = panel.w
          h = panel.h
        }

        datasource = {
          type = "grafana-azure-monitor-datasource"
          uid  = data.grafana_data_source.azure_monitor.uid
        }

        fieldConfig = {
          defaults = {
            unit = panel.unit
          }
          overrides = []
        }

        options = {
          legend = {
            displayMode = "list"
            placement   = "bottom"
          }
          tooltip = {
            mode = "multi"
            sort = "desc"
          }
        }

        targets = [
          {
            refId    = "A"
            queryType = "Azure Log Analytics"

            datasource = {
              type = "grafana-azure-monitor-datasource"
              uid  = data.grafana_data_source.azure_monitor.uid
            }
            
            azureLogAnalytics = {
              query        = panel.query
              resources    = [data.terraform_remote_state.aks_container_platform.outputs.log_analytics_workspace_resource_id]
              resultFormat = "time_series"
              timeColumn   = "TimeGenerated"
              dashboardTime = true
            }
          }
        ]
      }
    ]
  })
}
