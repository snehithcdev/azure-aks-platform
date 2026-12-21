output "resource_group_name" {
  description = "Resource group for shared services"
  value       = azurerm_resource_group.shared.name
}

output "log_analytics_workspace_id" {
  description = "ID of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.main.id
}

output "log_analytics_workspace_name" {
  description = "Name of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.main.name
}
output "key_vault_id" {
  description = "ID of the Key Vault"
  value       = azurerm_key_vault.main.id
}

output "key_vault_name" {
  description = "Name of the Key Vault"
  value       = azurerm_key_vault.main.name
}
output "acr_name" {
  description = "Name of the container registry."
  value       = azurerm_container_registry.main.name
}

output "acr_login_server" {
  description = "Login server for pushing and pulling images (e.g. acrname.azurecr.io)."
  value       = azurerm_container_registry.main.login_server
}

output "acr_id" {
  description = "Resource ID of the container registry, used for role assignments."
  value       = azurerm_container_registry.main.id
}