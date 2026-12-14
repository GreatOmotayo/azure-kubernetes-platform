variable "resource_group_name" {
  description = "Resource group containing the container registry"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "law_name" {
  description = "Log Analytics resource name"
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}