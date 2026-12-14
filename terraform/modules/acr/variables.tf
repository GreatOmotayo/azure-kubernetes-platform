variable "resource_group_name" {
  description = "Resource group containing the container registry"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "name" {
  description = "Globally unique Azure Container Registry name"
  type        = string
}

variable "sku" {
  description = "ACR SKU"
  type        = string
}

variable "tags" {
  description = "Tags applied to the registry"
  type        = map(string)
  default     = {}
}