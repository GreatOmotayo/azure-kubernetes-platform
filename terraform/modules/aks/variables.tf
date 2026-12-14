variable "name" {
  description = "AKS cluster name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group containing AKS"
  type        = string
}

variable "subnet_id" {
  description = "AKS subnet ID"
  type        = string
}

variable "dns_prefix" {
  description = "DNS prefix for AKS"
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version"
  type        = string
  default     = null
}

variable "system_node_count" {
  description = "Number of system nodes"
  type        = number
  default     = 1
}

variable "user_node_count" {
  description = "Number of user nodes"
  type        = number
  default     = 1
}

variable "gpu_node_count" {
  description = "Number of GPU nodes"
  type        = number
  default     = 1
}

variable "user_min_count" {
  description = "Minimum number of user nodes"
  type        = number
  default     = 2
}

variable "gpu_min_count" {
  description = "Minimum number of GPU nodes"
  type        = number
  default     = 0
}

variable "user_max_count" {
  description = "Maximum number of user nodes"
  type        = number
  default     = 3
}

variable "gpu_max_count" {
  description = "Maximum number of GPU nodes"
  type        = number
  default     = 1
}

variable "system_vm_size" {
  description = "VM size for system node pool"
  type        = string
  default     = "Standard_D2s_v3"
}

variable "user_vm_size" {
  description = "VM size for user node pool"
  type        = string
  default     = "Standard_D2s_v3"
}

variable "gpu_vm_size" {
  description = "VM size for user node pool"
  type        = string
  default     = "Standard_NC4as_T4_v3"
}

variable "tags" {
  description = "Tags applied to AKS"
  type        = map(string)
  default     = {}
}

variable "cluster_identity_id" {
  description = "Resource ID of the AKS user-assigned managed identity"
  type        = string
}

variable "tenant_id" {
  description = "Microsoft Entra tenant ID"
  type        = string
}

variable "configuration_settings" {
  description = "Configuration settings for AKS"
  type        = map(string)
  default     = {}
}

variable "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics workspace"
  type        = string
}