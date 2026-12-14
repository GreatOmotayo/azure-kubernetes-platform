variable "name" {
  description = "PostgreSQL Flexible Server name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for PostgreSQL"
  type        = string
}

variable "delegated_subnet_id" {
  description = "Delegated PostgreSQL subnet ID"
  type        = string
}

variable "private_dns_zone_id" {
  description = "PostgreSQL private DNS zone ID"
  type        = string
}

variable "administrator_login" {
  description = "PostgreSQL administrator username"
  type        = string
}

variable "administrator_password" {
  description = "PostgreSQL administrator password"
  type        = string
  sensitive   = true
}

variable "postgresql_version" {
  description = "PostgreSQL engine version"
  type        = string
  default     = "16"
}

variable "sku_name" {
  description = "PostgreSQL compute SKU"
  type        = string
  default     = "B_Standard_B1ms" #B_Standard_B1ms
}

variable "storage_mb" {
  description = "PostgreSQL storage in MB"
  type        = number
  default     = 32768
}