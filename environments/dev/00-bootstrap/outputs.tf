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

output "github_plan_client_id" {
  description = "Client ID of the plan identity (used by pull request workflows)."
  value       = azurerm_user_assigned_identity.github_plan.client_id
}

output "github_apply_client_id" {
  description = "Client ID of the apply identity (used by the dev environment)."
  value       = azurerm_user_assigned_identity.github_apply.client_id
}

output "tenant_id" {
  description = "Entra ID tenant ID for OIDC sign-in."
  value       = data.azurerm_client_config.current.tenant_id
}

output "subscription_id" {
  description = "Subscription the pipeline deploys to."
  value       = data.azurerm_client_config.current.subscription_id
}

output "github_images_client_id" {
  description = "Client ID of the image identity (used by the image pipeline to push to ACR)."
  value       = azurerm_user_assigned_identity.github_images.client_id
}

output "github_images_principal_id" {
  description = "Principal ID of the image identity (used to grant AcrPush on the registry)."
  value       = azurerm_user_assigned_identity.github_images.principal_id
}