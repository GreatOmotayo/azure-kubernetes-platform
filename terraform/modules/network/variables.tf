variable "resource_group_name" {
  description = "Resource group containing the virtual network"
  type        = string
}

variable "location" {
  description = "Azure Region"
  type        = string
}

variable "vnet_name" {
  description = "Virtual Network name"
  type        = string
}

variable "address_space" {
  description = "AKS address space"
  type        = list(string)
}

variable "aks_subnet_name" {
  description = "AKS subnet name"
  type        = string
}

variable "aks_subnet_address_prefixes" {
  description = "AKS subnet address prefixes"
  type        = list(string)
}

variable "tags" {
  description = "Tags applied to network resources"
  type        = map(string)
  default     = {}
}