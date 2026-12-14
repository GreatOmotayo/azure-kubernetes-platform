
resource "azurerm_monitor_scheduled_query_rules_alert_v2" "availability_failure" {
  name                = "alert-ecommerce-availability-failure"
  resource_group_name = var.resource_group_name
  location            = var.location

  display_name = "Ecommerce - External Availability Test Failed"
  description  = "Triggers when an external Application Insights availability test fails."

  enabled             = true
  evaluation_frequency = "PT1M"
  window_duration      = "PT5M"

  # The Log Analytics workspace containing AppAvailabilityResults.
  scopes = [
    var.log_analytics_workspace_resource_id
  ]

  severity                 = 2
  auto_mitigation_enabled  = true

  criteria {
    query = <<-KQL
        AppAvailabilityResults
        | where TimeGenerated >= ago(5m)
        | summarize FailedTests = countif(Success == false)
        KQL

    time_aggregation_method = "Maximum"
    metric_measure_column  = "FailedTests"
    operator               = "GreaterThan"
    threshold              = 0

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
