variable "resource_group_name" {
  description = "Resource group containing the container registry"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "app_insight_name" {
  description = "App Insight resource name"
  type        = string
}

variable "workspace_id" {
  description = "Log Analytics workspace ID"
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}