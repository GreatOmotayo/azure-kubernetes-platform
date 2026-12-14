variable "data_collection_endpoint_name" {
  description = "The name of the data collection endpoint."
  type        = string
}

variable "data_collection_kind" {
  description = "The kind of the data collection endpoint."
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group in which to create the data collection endpoint."
  type        = string
}

variable "location" {
  description = "The location of the data collection endpoint."
  type        = string
}

variable "tags" {
  description = "A map of tags to assign to the data collection endpoint."
  type        = map(string)
}

variable "data_collection_rule_name" {
  description = "The name of the data collection rule."
  type        = string
}

variable "monitor_workspace_id" {
  description = "The ID of the monitor workspace to which the data collection rule will send data."
  type        = string
}

variable "log_analytics_workspace_id" {
  description = "The ID of the Log Analytics workspace to which the data collection rule will send data."
  type        = string
}

variable "data_collection_rule_name_for_log_analytics" {
  description = "The name of the data collection rule for Azure Monitor Container Insights."
  type        = string
}
