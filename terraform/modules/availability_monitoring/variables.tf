variable "application_insights_id" {
  description = "Resource ID of the existing Application Insights component"
  type        = string
}

variable "location" {
  description = "Azure region of the Application Insights component"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group containing Application Insights"
  type        = string
}

variable "public_application_url" {
  description = "Public URL of the Products API availability endpoint"
  type        = string
}

variable "tags" {
  description = "Tags to apply to the Application Insights web test"
  type        = map(string)
  default     = {}
}