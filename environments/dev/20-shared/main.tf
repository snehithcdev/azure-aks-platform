locals {
  name_suffix = "${var.project}-${var.environment}"
}

# Resource group for shared services
resource "azurerm_resource_group" "shared" {
  name     = "rg-${var.project}-shared-${var.environment}"
  location = var.location
  tags     = var.tags
}

# Log Analytics workspace for central logging
resource "azurerm_log_analytics_workspace" "main" {
  name                = "log-${local.name_suffix}"
  location            = var.location
  resource_group_name = azurerm_resource_group.shared.name
  sku                 = "PerGB2018"
  retention_in_days   = var.log_analytics_retention_days
  tags                = var.tags
  daily_quota_gb      = var.log_analytics_daily_quota_gb
}