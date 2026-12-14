variable "environment" {
  description = "Resource env"
  type        = string
}

variable "alert_email_address" {
  description = "Email address to receive alerts"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

variable "location" {
  description = "Resource location"
  type        = string
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
}

variable "azure_monitor_workspace_id" {
  description = "Azure Monitor Workspace ID"
  type        = string
}

variable "cluster_name" {
  description = "AKS cluster name"
  type        = string
}

variable "log_analytics_workspace_resource_id" {
  description = "Azure Log Analytics workspace ID"
  type = string
}
