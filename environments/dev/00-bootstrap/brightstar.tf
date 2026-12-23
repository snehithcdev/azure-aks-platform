# --- brightstar: plan robot (read-only, runs on PRs and main) ---
resource "azurerm_user_assigned_identity" "brightstar_plan" {
  name                = "id-brightstar-github-plan-${var.environment}"
  location            = var.location
  resource_group_name = azurerm_resource_group.cicd.name
  tags                = merge(var.tags, { project = "brightstar" })
}

resource "azurerm_federated_identity_credential" "brightstar_pull_request" {
  name                      = "brightstar-pull-request"
  user_assigned_identity_id = azurerm_user_assigned_identity.brightstar_plan.id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = "https://token.actions.githubusercontent.com"
  subject                   = "repo:${var.brightstar_repository}:pull_request"
}

resource "azurerm_federated_identity_credential" "brightstar_main" {
  name                      = "brightstar-main"
  user_assigned_identity_id = azurerm_user_assigned_identity.brightstar_plan.id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = "https://token.actions.githubusercontent.com"
  subject                   = "repo:${var.brightstar_repository}:ref:refs/heads/main"
}

resource "azurerm_role_assignment" "brightstar_plan_reader" {
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Reader"
  principal_id         = azurerm_user_assigned_identity.brightstar_plan.principal_id
}

resource "azurerm_role_assignment" "brightstar_plan_state" {
  scope                = azurerm_storage_account.state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.brightstar_plan.principal_id
}

# --- brightstar: apply robot (makes changes, only in the "dev" environment) ---
resource "azurerm_user_assigned_identity" "brightstar_apply" {
  name                = "id-brightstar-github-apply-${var.environment}"
  location            = var.location
  resource_group_name = azurerm_resource_group.cicd.name
  tags                = merge(var.tags, { project = "brightstar" })
}

resource "azurerm_federated_identity_credential" "brightstar_env_dev" {
  name                      = "brightstar-environment-dev"
  user_assigned_identity_id = azurerm_user_assigned_identity.brightstar_apply.id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = "https://token.actions.githubusercontent.com"
  subject                   = "repo:${var.brightstar_repository}:environment:dev"
}

# --- brightstar: its own resource group (the apply robot's playground) ---
resource "azurerm_resource_group" "brightstar" {
  name     = "rg-brightstar-aks-${var.environment}"
  location = var.location
  tags     = merge(var.tags, { project = "brightstar" })
}

resource "azurerm_role_assignment" "brightstar_apply_contributor" {
  scope                = azurerm_resource_group.brightstar.id
  role_definition_name = "Contributor"
  principal_id         = azurerm_user_assigned_identity.brightstar_apply.principal_id
}

resource "azurerm_role_assignment" "brightstar_apply_state" {
  scope                = azurerm_storage_account.state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.brightstar_apply.principal_id
}

data "azurerm_subnet" "aks_nodes" {
  name                 = "snet-aks-nodes"
  virtual_network_name = "vnet-aksplat-spoke-dev"
  resource_group_name  = "rg-aksplat-network-dev"
}

resource "azurerm_role_assignment" "brightstar_apply_subnet" {
  scope                = data.azurerm_subnet.aks_nodes.id
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_user_assigned_identity.brightstar_apply.principal_id
}

resource "azurerm_role_assignment" "brightstar_apply_rbac_admin" {
  # May only grant or remove: AcrPull, Network Contributor, AKS RBAC Cluster Admin, Key Vault Secrets User.
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Role Based Access Control Administrator"
  principal_id         = azurerm_user_assigned_identity.brightstar_apply.principal_id

  condition_version = "2.0"
  condition         = <<-EOT
    (
      (!(ActionMatches{'Microsoft.Authorization/roleAssignments/write'}))
      OR
      (@Request[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {7f951dda-4ed3-4680-a7ca-43fe172d538d, 4d97b98b-1d4f-4787-a291-c67834d212e7, b1ff04bb-8a4e-4dc4-8eb5-8693973ce19b, 4633458b-17de-408a-b874-0445c86b69e6})
    )
    AND
    (
      (!(ActionMatches{'Microsoft.Authorization/roleAssignments/delete'}))
      OR
      (@Resource[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {7f951dda-4ed3-4680-a7ca-43fe172d538d, 4d97b98b-1d4f-4787-a291-c67834d212e7, b1ff04bb-8a4e-4dc4-8eb5-8693973ce19b, 4633458b-17de-408a-b874-0445c86b69e6})
    )
  EOT
}

output "brightstar_plan_client_id" {
  description = "Client ID of the brightstar plan robot (AZURE_CLIENT_ID for PR plans)."
  value       = azurerm_user_assigned_identity.brightstar_plan.client_id
}

output "brightstar_apply_client_id" {
  description = "Client ID of the brightstar apply robot (AZURE_CLIENT_ID for dev applies)."
  value       = azurerm_user_assigned_identity.brightstar_apply.client_id
}
