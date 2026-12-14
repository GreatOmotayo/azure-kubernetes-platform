
locals {
  application_alerts = {
    http-5xx = {
      display_name = "Ecommerce - High HTTP 5xx Errors"
      description  = "More than five HTTP 5xx responses in five minutes."

      query = <<-KQL
        AppRequests
        | where TimeGenerated >= ago(5m)
        | summarize FailedRequests =
            countif(toint(ResultCode) between (500 .. 599))
        | project FailedRequests
      KQL

      measure_column = "FailedRequests"
      aggregation    = "Maximum"
      operator       = "GreaterThan"
      threshold      = 5
    }

    high-request-latency = {
      display_name = "Ecommerce - High Request Latency"
      description  = "Application request P95 latency exceeds two seconds."

      query = <<-KQL
        AppRequests
        | where TimeGenerated >= ago(5m)
        | where Url !contains 'healthy'
        | summarize P95LatencyMs = percentile(DurationMs, 95)
        | project P95LatencyMs
      KQL

      measure_column = "P95LatencyMs"
      aggregation    = "Maximum"
      operator       = "GreaterThan"
      threshold      = 2000
    }

    high-availability = {
      display_name = "Ecommerce - High Availability"
      description  = "Application Availability is below 95% in five minutes."

      query = <<-KQL
        AppRequests
        | where TimeGenerated >= ago(1h)
        | where Url !contains 'healthy'
        | summarize TotalRequest = count(),
                    failedRequest = countif(Success == false),
                    successRequest = countif(Success == true)
        | extend successPercentage = round( 100.0 * successRequest / TotalRequest, 2)
      KQL

      measure_column = "successPercentage"
      aggregation    = "Maximum"
      operator       = "LessThan"
      threshold      = 95
    }

    dependency-failures = {
      display_name = "Ecommerce - Dependency Failures"
      description  = "Three or more failed dependency calls in five minutes."

      query = <<-KQL
        AppDependencies
        | where TimeGenerated >= ago(5m)
        | summarize FailedDependencies =
            countif(Success == false)
        | project FailedDependencies
      KQL

      measure_column = "FailedDependencies"
      aggregation    = "Maximum"
      operator       = "GreaterThanOrEqual"
      threshold      = 3
    }
  }
}

resource "azurerm_monitor_scheduled_query_rules_alert_v2" "application" {
  for_each = local.application_alerts

  name                = "alert-ecommerce-${each.key}"
  resource_group_name = var.resource_group_name
  location            = var.location

  display_name = each.value.display_name
  description  = each.value.description

  enabled              = true
  evaluation_frequency = "PT1M"
  window_duration      = "PT5M"

  scopes = [
    var.log_analytics_workspace_resource_id
  ]

  severity                = 2
  auto_mitigation_enabled = true

  criteria {
    query                   = each.value.query
    time_aggregation_method = each.value.aggregation
    metric_measure_column   = each.value.measure_column
    operator                = each.value.operator
    threshold               = each.value.threshold

    failing_periods {
      minimum_failing_periods_to_trigger_alert = 1
      number_of_evaluation_periods             = 1
    }
  }

  action {
    action_groups = [
      azurerm_monitor_action_group.this.id
    ]
  }
}
