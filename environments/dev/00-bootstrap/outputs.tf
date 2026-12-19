output "resource_group_name" {
  description = "Resource group that holds Terraform state"
  value       = azurerm_resource_group.state.name
}

output "storage_account_name" {
  description = "Storage account that holds Terraform state"
  value       = azurerm_storage_account.state.name
}

output "container_name" {
  description = "Blob container for state files"
  value       = azurerm_storage_container.tfstate.name
}