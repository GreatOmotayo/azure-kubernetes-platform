variable "grafana_name" {
  description = "The name of the Grafana instance."
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group in which to create the Grafana instance."
  type        = string
}

variable "location" {
  description = "The location of the Grafana instance."
  type        = string
}

variable "grafana_version" {
  description = "The major version of Grafana to deploy."
  type        = string
  default     = "13"
}

variable "tags" {
  description = "A map of tags to assign to the Grafana instance."
  type        = map(string)
}

variable "monitor_workspace_id" {
  description = "The ID of the monitor workspace to which the Grafana instance will be integrated."
  type        = string
}