variable "location" {
  description = "Azure region for the development environment"
  type        = string
  default     = "Central US"
}

variable "ag_location" {
  description = "Location for the action group"
  type        = string
  default     = "East US"
}

variable "project_name" {
  description = "Project Name"
  type        = string
  default     = "aks-kubernetes-platform"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "development"
}

variable "project_tags" {
  description = "Project Tags"
  type        = map(string)
  default = {
    project     = "aks-project"
    environment = "development"
    managed_by  = "terraform"
  }
}

variable "user_principal_id" {
  type = string
}

variable "group_principal_id" {
  type = string
}

variable "alert_email_address" {
  description = "Email address to receive alerts"
  type        = string
}

variable "postgresql_admin_password" {
  description = "PostgreSQL administrator password"
  type        = string
  sensitive   = true
}

variable "postgresql_user_password" {
  description = "PostgreSQL user password"
  type        = string
  sensitive   = true
}

variable "public_application_url" {
  description = "Public Endpoint of AKS"
  type = string
}