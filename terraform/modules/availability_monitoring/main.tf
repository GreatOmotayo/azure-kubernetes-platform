resource "azurerm_application_insights_standard_web_test" "ecommerce_availability" {
  name                    = "ecommerce-products-availability"
  resource_group_name     = var.resource_group_name
  location                = var.location
  application_insights_id = var.application_insights_id

  description   = "External availability test for the ecommerce Products API"
  enabled       = true
  frequency     = 300
  timeout       = 30
  retry_enabled = true

  geo_locations = [
    "us-va-ashburn-edge",
    "us-il-chicago-edge"
  ]

  request {
    url                              = var.public_application_url
    http_verb                        = "GET"
    follow_redirects_enabled         = true
    parse_dependent_requests_enabled = false
  }

  validation_rules {
    expected_status_code       = 200
    # ssl_check_enabled          = true
    # ssl_cert_remaining_lifetime = 7
  }

  tags = var.tags
}