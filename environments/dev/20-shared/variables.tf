variable "location" {
  description = "Azure region for the shared resources"
  type        = string
}

variable "environment" {
  description = "Environment name, used in resource names"
  type        = string
}

variable "project" {
  description = "Short project name, used in resource names"
  type        = string
}

variable "tags" {
  description = "Tags applied to every resource"
  type        = map(string)
  default     = {}
}

variable "log_analytics_retention_days" {
  description = "Number of days to keep logs in the Log Analytics workspace (30-730)"
  type        = number
  default     = 30

  validation {
    condition     = var.log_analytics_retention_days >= 30 && var.log_analytics_retention_days <= 730
    error_message = "log_analytics_retention_days must be between 30 and 730."
  }
}
variable "log_analytics_daily_quota_gb" {
  description = "Daily ingestion cap in GB for Log Analytics. -1 means no cap."
  type        = number
  default     = -1

  validation {
    condition     = var.log_analytics_daily_quota_gb == -1 || var.log_analytics_daily_quota_gb > 0
    error_message = "log_analytics_daily_quota_gb must be -1 (no cap) or greater than 0."
  }
}
variable "enable_kv_private_endpoint" {
  description = "Create the Key Vault private endpoint. Set to false to remove it (for example, to save cost in dev)"
  type        = bool
  default     = true
}
variable "key_vault_admin_object_id" {
  description = "Entra ID object ID granted Key Vault Administrator. Explicit so the result does not depend on who runs Terraform."
  type        = string
}

variable "acr_push_principal_id" {
  description = "Principal ID of the image pipeline identity, granted AcrPush on the registry."
  type        = string
}