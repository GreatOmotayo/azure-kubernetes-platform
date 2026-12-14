variable "resource_group_name" {
  description = "Resource Group Name"
  type        = string
}

variable "snapshot_resource_group_name" {
  description = "Resource Group Name"
  type        = string
}

variable "location" {
  description = "Azure Region"
  type        = string
}

variable "tags" {
  description = "Tags applied to the Resource Group"
  type        = map(string)
  default     = {}
}

